# Hazkey

Custom keybindings for Hazkey on NixOS.

The `fcitx5-hazkey` addon is built from source to apply custom patches, while
the other components are managed by `nix-hazkey`.

## Keybindings

| Key    | Action                                       |
| ------ | -------------------------------------------- |
| Ctrl+N | Select the next candidate                    |
| Ctrl+P | Select the previous candidate                |
| Ctrl+R | Convert to fullwidth alphanumeric characters |

All other default keybindings are preserved.

## Updating

1. Check the latest
   [Hazkey release](https://github.com/7ka-Hiira/hazkey/releases).

2. Update the `nix-hazkey` flake input.

   ```sh
   nix flake update nix-hazkey
   ```

3. Update the version and source hash in `package.nix`. Keep the addon and
   server versions in sync.

4. Check out the corresponding upstream release and verify that the patch still
   applies.

   ```sh
   git apply --check /path/to/custom-keybindings.patch
   ```

5. If the patch no longer applies, modify `fcitx5-hazkey/src/hazkey_state.cpp`
   and regenerate the patch from the repository root.

   ```sh
   git diff --default-prefix --no-relative \
     > /path/to/custom-keybindings.patch
   ```

6. Rebuild NixOS.

   ```sh
   sudo nixos-rebuild switch --flake . -L
   ```

7. Restart Fcitx5 to load the newly built addon.

   ```sh
   fcitx5 -r -d
   ```

8. Verify that the custom keybindings work as expected.

## Troubleshooting

Check the build log to verify that the patch was applied.

```sh
nix log /nix/store/<hash>-fcitx5-hazkey-<version>
```

If the source root is `fcitx5-hazkey-bin`, the prebuilt addon is being used
instead of the custom source-built addon.

## References

- [Hazkey](https://github.com/7ka-Hiira/hazkey)
- [nix-hazkey](https://github.com/aster-void/nix-hazkey)
