# nix-config

Personal system and user configuration managed with Nix.

## Overview

This setup uses:

- **Nix Flakes** for reproducible configuration
- **NixOS** for NixOS system-level configuration
- **nix-darwin** for macOS system-level configuration
- **Home Manager** for user-level dotfiles and programs

Supported configurations:

| Configuration            | Platform        | Architecture     |
| ------------------------ | --------------- | ---------------- |
| `beelink`                | NixOS           | `x86_64-linux`   |
| `mac-mini`               | macOS           | `aarch64-darwin` |
| `macbook-air`            | macOS           | `aarch64-darwin` |

## Repository layout

| Path | What belongs here |
| ---- | ----------------- |
| `flake.nix` | Inputs, host outputs, and development tooling |
| `hosts/<name>/` | Host identity, platform, state version, and module selection |
| `modules/common/`, `modules/nixos/`, `modules/darwin/` | Shared and platform-specific system settings |
| `home/common/`, `home/linux/`, `home/darwin/` | Shared and platform-specific Home Manager settings |
| `dotfiles/` | Native application configuration |
| `packages/` | Local Nix packages |

To add a machine, add a directory under `hosts/`, select its system and
Home Manager modules there, and register its output in `flake.nix`. To add an
application, use the module that owns its installation and place its native
configuration under `dotfiles/<app>/`.

### Mutable dotfiles

Home Manager links to the checkout at `<XDG projects directory>/nix-config`
(`~/Projects/nix-config` on the configured hosts). A layout change requires
activating the new generation once. After that, edits to the linked files
are visible to applications without rebuilding. An application may need
to reload its configuration.

### Migrate an existing checkout

Keep the old and new link targets available during activation. In the separate
candidate checkout, stage the intended changes, including new files. Evaluate
and build the target host without activating it. Export the staged patch with
`git diff --cached --no-renames --binary --full-index <base>`. Treat file moves
as additions and deletions so that both halves can be applied independently.

Before touching the active checkout, record the current system generation,
the base Git revision, and a recovery path for host-local state. Confirm that
the active checkout has that base and no staged or unstaged changes. Inspect
ignored state at both sets of link targets. Keep credential files out of
the patch and verify that any existing GitHub CLI login or SSH identity at the
new destination is the intended one. Keep credentials in the platform's local
credential storage or an SSH agent. Record and preserve host-specific ownership
and permissions where needed. Git tracks the executable bit of regular files.
Resolve conflicts before proceeding. Carry over required local preferences
such as Luciole's `luciole/settings.toml` without overwriting a destination
file. Carry over or regenerate Noctalia's `hypr/noctalia.lua` before using the
Hyprland session because `hyprland.lua` loads it at startup.

In the active checkout, with `patch` set to the absolute path of the
`--no-renames` patch, pause applications that rewrite tracked files in place
(for example, Fcitx5). Refresh the index metadata and check both halves before
staging the new link targets. If the refresh or checks fail, preserve any local
edits and resolve the mismatch before retrying.

```sh
git update-index --refresh
git apply --check --index --whitespace=nowarn --include='.gitignore' --include='dotfiles/**' "$patch"
git apply --check --index --whitespace=nowarn --exclude='.gitignore' --exclude='dotfiles/**' "$patch"
git apply --index --whitespace=nowarn --include='.gitignore' --include='dotfiles/**' "$patch"
```

Check that the new link targets are readable and that the old targets still
resolve. Activate the new generation from the separate, fully prepared
candidate checkout. The mutable links resolve through the active checkout
under the XDG projects directory. Verify the links and affected applications,
including GitHub CLI and SSH, and then finish the file moves in the active
checkout.

```sh
git apply --index --whitespace=nowarn --exclude='.gitignore' --exclude='dotfiles/**' "$patch"
```

For the macOS activation and rollback commands, see
[Migrate an existing macOS checkout](#migrate-an-existing-macos-checkout).

To roll back, first restore the old link targets. If the second half of the
patch was applied and its tracked files still match on disk and in the index,
reverse it while leaving the new targets available.

```sh
git apply --check --reverse --index --whitespace=nowarn --exclude='.gitignore' --exclude='dotfiles/**' "$patch"
git apply --reverse --index --whitespace=nowarn --exclude='.gitignore' --exclude='dotfiles/**' "$patch"
```

If the reverse check fails, recover the old link targets from the recorded
base in a separate checkout and reconcile any newer edits before restoring
the files. Activate the recorded old system generation, check its links and
applications, and then decide whether to remove the staged new files. Keep
host-local data and any changes written by applications during the migration.

## Development

Enter the dev shell:

```sh
just dev
```

Run format:

```sh
just fmt
```

Run checks:

```sh
just check
```

## NixOS

### Initial Setup

1. [Download Minimal ISO image](https://nixos.org/download/#nixos-iso)

2. [Create bootable USB flash drive from a Terminal on macOS](https://nixos.org/manual/nixos/stable/#sec-booting-from-usb-macos)
(or [Linux](https://nixos.org/manual/nixos/stable/#sec-booting-from-usb-linux))

   1. Plug in the USB flash drive.

   2. Find the corresponding device with diskutil list.
   You can distinguish them by their size.

       ```sh
       diskutil list external physical

       ...
       /dev/diskN (external, physical):
          #:                       TYPE NAME                    SIZE       IDENTIFIER
          0:     FDisk_partition_scheme                        *62.5 GB    diskN
          1:                       0xEF                         3.1 MB     diskNs2
                           (free space)                         62.5 GB    -c
       ...
       ```

   3. Make sure all partitions on the device are properly unmounted.
   Replace diskN with your device (e.g. disk4).

      ```sh
      diskutil unmountDisk /dev/diskN
      ```

   4. Then use the dd utility to write the image to the USB flash drive.

      ```sh
      sudo dd if=~/Downloads/nixos-minimal.iso of=/dev/rdisk4 bs=4m
      ```

      After dd completes, a GUI dialog “The disk you inserted was not readable
      by this computer” will pop up, which can be ignored.

   5. Eject the disk when it is finished.

      ```sh
      sync
      diskutil eject /dev/diskN
      ```

3. [Booting from the install medium](https://nixos.org/manual/nixos/stable/#sec-installation-booting)

   1. Plug in the install drive. Then turn on or restart your computer.

   2. Open the boot menu by pressing the appropriate key (e.g. F7),
   which is usually shown on the display on early boot.
   Select the USB flash drive (the option usually contains the word “USB”).

   3. Shortly after selecting the appropriate boot drive,
   you should be presented with a menu with different installer options.
   Leave the default and wait (or press Enter to speed up).

4. [Install NixOS](https://nixos.org/manual/nixos/stable/#sec-installation-manual)

   1. Log in as `root`.

      The installer automatically logs in as the `nixos` user.
      Its password is empty, so `sudo` does not require a password.

      ```sh
      sudo -i
      ```

   2. [Connect to the network.](https://nixos.org/manual/nixos/stable/#sec-installation-manual-networking)

      ```sh
      nmtui
      ```

   3. Clone this repository.

      ```sh
      git clone https://github.com/chikuwasaurus/nix-config.git
      cd nix-config
      ```

   4. [Identify the target disk.](https://github.com/nix-community/disko/blob/master/docs/quickstart.md#step-3-retrieve-the-disk-name)

      List the available block devices:

      ```sh
      lsblk -o NAME,SIZE,MODEL,SERIAL,TYPE

      NAME          SIZE MODEL           SERIAL       TYPE
      zram0        13.6G                              disk
      nvme0n1     931.5G CT1000P3PSSD8   25144F77626C disk
      ├─nvme0n1p1     1G                              part
      └─nvme0n1p2 930.5G                              part
      sda          29.3G USB Flash Drive 1234567890   disk
      └─sda1       29.3G                              part
      ```

      Make sure that the target is the internal SSD rather than
      the installation USB drive.
      The target disk may look like this:

      `/dev/nvme0n1`

      To find its persistent device path, run:

      ```sh
      ls -l /dev/disk/by-id/ | grep nvme
      ```

      The persistent path may look like this:

      `/dev/disk/by-id/nvme-CT1000P3PSSD8_25144F77626C`

   5. Check `nix-config/hosts/beelink/disko.nix`.

      Before running disko, verify that the `device` value in disko.nix
      points to the correct disk:

      `disko.devices.disk.main.device = "/dev/disk/by-id/nvme-CT1000P3PSSD8_25144F77626C";`

      If the device path does not exist on the machine being installed,
      update disko.nix before continuing.

   6. [Partition, format and mount the target disks.](https://github.com/nix-community/disko/blob/master/docs/quickstart.md#step-6-run-disko-to-partition-format-and-mount-your-disks)

      ```sh
      nix run \
         --extra-experimental-features "nix-command flakes" \
         github:nix-community/disko/latest -- \
         --mode destroy,format,mount \
         --flake .#beelink \
         --root-mountpoint /mnt \
         --yes-wipe-all-disks
      ```

   7. Install NixOS.

      ```sh
      nixos-install --root /mnt --flake .#beelink
      ```

   8. Set the user password.

      Replace `<username>` with the configured NixOS user name.

      ```sh
      nixos-enter --root /mnt -c "passwd <username>"
      ```

   9. Copy the repository into the installed system.

      This step is required because the Home Manager configuration uses
      out-of store symlinks that point to this repository.

      Replace `<username>` with the configured NixOS user name.

      ```sh
      mkdir -p "/mnt/home/<username>/Projects"
      cp -a . "/mnt/home/<username>/Projects/nix-config"
      nixos-enter --root /mnt -c "chown -R <username>:users /home/<username>/Projects/nix-config"
      ```

   10. Reboot into the installed system.

       ```sh
       reboot
       ```

       Remove the installation USB drive when the machine restarts.

### Daily Usage

- Build and apply NixOS system and Home Manager changes:

  ```sh
  just nixos
  ```

- Update flake inputs (dependencies):

  ```sh
  just nixos-update
  ```

## macOS

### Migrate an existing macOS checkout

Follow the [two-phase migration](#migrate-an-existing-checkout). On each Mac,
set `candidate` to the absolute path of the prepared checkout and `host` to
`mac-mini` or `macbook-air` for that machine. Before phase one, record the
generation number shown by the system profile link and check that the profile
and running system resolve to the same store path. Keep the old generation
available until the migration is verified.

```sh
readlink /nix/var/nix/profiles/system
readlink -f /nix/var/nix/profiles/system
readlink -f /run/current-system
nix build --no-link --no-update-lock-file --no-write-lock-file \
  "$candidate#darwinConfigurations.$host.system"
```

After applying phase one, check both link target trees. Account for local
state under the old GitHub CLI and SSH directories. Home Manager links the
whole directories, so ignored state such as `gh/hosts.yml` and SSH known-hosts
files will no longer be visible at the same home paths after the switch.
Preserve the originals and reconcile any needed state locally with its
permissions intact. Use the intended macOS Keychain credentials and SSH
agent or identities. Keep credentials out of the patch and the Git index.

Run the switch from a local session. Activation runs Homebrew Bundle with
`cleanup = "zap"`, which can remove unmanaged software and associated data.
Review and preserve anything you need before switching or rolling back.

```sh
sudo darwin-rebuild switch --flake "$candidate#$host" \
  --no-update-lock-file --no-write-lock-file
```

Check the resolved paths for `~/.ssh`, `~/.config/gh`,
`~/.config/ghostty/config.ghostty`, and `/etc/codex/config.toml` before applying
phase two. If Raycast has a manually registered Ghostty script, update its
path to `dotfiles/raycast/scripts/ghostty-new-window.applescript`.

For rollback, restore the old link targets as described above and leave
the new targets available until the old generation is active. If activation
failed during phase one, the old targets should still be present. In either
case set `old_generation` to the recorded generation number and run:

```sh
sudo darwin-rebuild --switch-generation "$old_generation"
```

Verify that `/run/current-system` and the links point back to their recorded
targets. Restore any manually changed Raycast path. Reconcile local changes
before removing the staged migration files.

### Initial Setup

1. Install [Nix](https://nixos.org/download/#nix-install-macos):

   ```sh
   sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install)
   ```

2. Clone this repository:

   ```sh
   git clone https://github.com/chikuwasaurus/nix-config.git ~/Projects/nix-config
   cd ~/Projects/nix-config
   ```

3. Build and apply the [nix-darwin](https://github.com/nix-darwin/nix-darwin) configuration
(this will also install Homebrew automatically):

   ```sh
   sudo nix run \
       --extra-experimental-features "nix-command flakes" \
       nix-darwin/master#darwin-rebuild -- switch --flake .
   ```

4. Restart your machine

### Daily Usage

- Build and apply macOS system and Home Manager changes:

  ```sh
  just darwin
  ```

- Update flake inputs (dependencies):

  ```sh
  just darwin-update
  ```
