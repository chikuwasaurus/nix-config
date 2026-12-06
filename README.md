# nix-config

Personal system and user configuration managed with Nix.

## Overview

This setup uses:

- **Nix Flakes** for reproducible configuration
- **NixOS** for NixOS system-level configuration
- **nix-darwin** for macOS system-level configuration
- **Home Manager** for user-level dotfiles and programs

Supported configurations:

| Configuration | Platform | Architecture     |
| ------------- | -------- | ---------------- |
| `beelink`     | NixOS    | `x86_64-linux`   |
| `mac-mini`    | macOS    | `aarch64-darwin` |
| `macbook-air` | macOS    | `aarch64-darwin` |

## Repository layout

| Path                                                   | What belongs here                                            |
| ------------------------------------------------------ | ------------------------------------------------------------ |
| `flake.nix`                                            | Inputs, host outputs, and development tooling                |
| `hosts/<name>/`                                        | Host identity, platform, state version, and module selection |
| `modules/common/`, `modules/nixos/`, `modules/darwin/` | Shared and platform-specific system settings                 |
| `home/common/`, `home/linux/`, `home/darwin/`          | Shared and platform-specific Home Manager settings           |
| `dotfiles/`                                            | Native application configuration                             |
| `packages/`                                            | Local Nix packages                                           |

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

Keep the checkout at that path and preserve host-local application state and
credentials. Before activating a generation that expects a different layout,
make its link targets available.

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

### Security Key

A
[Yubico Security Key C NFC](https://www.yubico.com/product/security-key-series/security-key-c-nfc/)
is used for WebAuthn passkeys, SSH authentication, and PAM authentication.

The security key is optional and is not required to install or use NixOS.
Keep authentication credentials outside the repository and the Nix store.

The LED flashes when user presence is required. Some commands may wait
for a touch without displaying a prompt.

#### Initial Setup

1. Connect the security key.

2. Verify that the device is recognized.

   ```sh
   ykman info
   fido2-token -L
   ```

3. Set the FIDO2 PIN if one has not already been configured.

   ```sh
   ykman fido access change-pin
   ```

#### Passkeys

Register the security key as a passkey through the browser on
WebAuthn-compatible services.

Select the hardware security key when prompted, enter the FIDO2 PIN,
and touch the security key when its LED flashes.

No additional system configuration or SSH key generation is required.

#### SSH Authentication

Generate a resident SSH key with PIN verification enabled.

```sh
ssh-keygen \
  -t ed25519-sk \
  -O resident \
  -O verify-required \
  -C "security-key"
```

Enter the FIDO2 PIN and touch the security key when its LED flashes.
The SSH key file passphrase may be left empty.

This generates the following files by default:

| Path                       | Description                        |
| -------------------------- | ---------------------------------- |
| `~/.ssh/id_ed25519_sk`     | Key handle and associated metadata |
| `~/.ssh/id_ed25519_sk.pub` | Public key                         |

The private key is protected by the security key and cannot be exported.

Display the public key:

```sh
cat ~/.ssh/id_ed25519_sk.pub
```

Register it as an authentication key in
[GitHub SSH and GPG keys](https://github.com/settings/keys).

Verify the registered key. Use the path you chose if you saved it under
a different name.

```sh
ssh -T -F none -o IdentitiesOnly=yes -o IdentityAgent=none \
  -o IdentityFile=none -i ~/.ssh/id_ed25519_sk git@github.com
```

SSH keys are independent of WebAuthn passkeys and must be registered
separately.

#### SSH Key Recovery

After reinstalling NixOS, retrieve the existing resident SSH key
instead of generating a new one.

```sh
mkdir -p ~/.ssh
chmod 700 ~/.ssh

cd ~/.ssh
ssh-keygen -K
```

Enter the FIDO2 PIN when prompted.

The recovered files are typically named:

- `id_ed25519_sk_rk`
- `id_ed25519_sk_rk.pub`

The recovered files are not discovered automatically by OpenSSH.
If no existing files use the default names, rename them:

```sh
mv -i id_ed25519_sk_rk id_ed25519_sk
mv -i id_ed25519_sk_rk.pub id_ed25519_sk.pub
```

Do not overwrite existing keys.

Verify the recovered key. If you renamed it, use its new path after `-i`.

```sh
ssh -T -F none -o IdentitiesOnly=yes -o IdentityAgent=none \
  -o IdentityFile=none -i ~/.ssh/id_ed25519_sk_rk git@github.com
```

The recovered public key does not need to be registered with GitHub again.

Only `~/.ssh/config` is managed by this repository.
Keep the generated SSH key files local.

#### PAM Authentication

The system uses [pam-u2f](https://github.com/Yubico/pam-u2f) for
FIDO2 authentication.

The authorization mapping (`/etc/u2f_keys`) is provisioned manually
to keep it outside the public repository and the Nix store.

1. Enroll the security key as the regular user.

   ```sh
   mapping=$(mktemp)
   pamu2fcfg > "$mapping"
   ```

   Touch the security key when its LED flashes.

   The command may wait for a touch without displaying a prompt.
   If the touch times out, the command may fail with `FIDO_ERR_RX`.

   Make sure enrollment succeeds before continuing.

2. Install the authorization mapping.

   ```sh
   test -s "$mapping" &&
     sudo test ! -e /etc/u2f_keys &&
     sudo install -o root -g root -m 600 "$mapping" /etc/u2f_keys
   ```

   This step must not overwrite an existing mapping.

   Remove the temporary file:

   ```sh
   rm "$mapping"
   ```

3. Verify authentication.

   Keep a root shell open while testing authentication in another terminal.

   ```sh
   sudo -k
   sudo whoami
   ```

   Verify that security key authentication requires a physical touch
   without prompting for the FIDO2 PIN.

   Disconnect the security key and repeat the test to verify
   password fallback.

Back up `/etc/u2f_keys` in a secure location.
After reinstalling NixOS, restore the mapping or re-enroll the security key.
Re-enrollment may be required if the hostname changes.

##### Add a backup key

1. Disconnect the primary key and connect only the backup key. As the
   regular user, enroll it without the username prefix.

   ```sh
   pamu2fcfg -n
   ```

   Touch the backup key when its LED flashes. Continue once enrollment succeeds
   and prints a credential starting with `:`.

2. Keep a root shell open and run `sudoedit /etc/u2f_keys`. Find the line
   beginning with your username followed by `:`. Append the entire new
   credential, including its leading `:`, to the end of that same line.
   Keep the primary credential and any other users' lines intact.

3. With only the backup key connected, run the following in another terminal.

   ```sh
   sudo -k
   sudo whoami
   ```

   Confirm it prints `root` after you touch the backup key. If sudo prompts
   for your password, the backup key has not been verified.

#### Security Considerations

- Keep SSH key handles and PAM authorization mappings outside the repository.
- Do not reuse the FIDO2 PIN as a system password.
- Touch-only PAM authentication verifies user presence, not user identity.
- Lock the session before leaving the machine unattended.
- Register a separate backup security key.
- Do not reset FIDO2 unless all existing credentials can be replaced.

#### References

- [Yubico pam-u2f documentation](https://developers.yubico.com/pam-u2f/)

- [pamu2fcfg manual](https://developers.yubico.com/pam-u2f/Manuals/pamu2fcfg.1.html)

- [OpenSSH ssh-keygen manual](https://man.openbsd.org/ssh-keygen)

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
