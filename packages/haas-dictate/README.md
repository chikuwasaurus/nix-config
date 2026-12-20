# Haas Dictation

## Updating speech.cpp

1. Update the release tag in `flake.nix`.

2. Set `version` in `packages/speech-cpp/default.nix` to the release tag without
   the leading `v`. Updating the flake input leaves this value unchanged.

3. Update the flake input.

   ```sh
   nix flake update speech-cpp
   ```

4. Rebuild the Beelink configuration.

   ```sh
   sudo nixos-rebuild switch --flake .#beelink
   ```

5. Check that the version in the Nix store path matches the version reported
   by the CLI.

   ```sh
   readlink -f "$(command -v speech)"
   speech --version
   speech devices
   ```

## Updating Models

The Haas and Silero VAD models are managed by speech.cpp.

Model revisions and checksums are defined in the speech.cpp model catalog.
Required models are automatically downloaded when needed after updating
speech.cpp.

To download the models manually:

```sh
speech pull haas-ja-v1.5 silero-vad
```

When switching to a different model name, check that `speech models` lists it.
If it is missing, update speech.cpp first. Update the `speech asr` command in
`dictate.sh` and the `speech pull` and `speech info` examples in this README,
then rebuild the Beelink configuration.

## Managing Models

```sh
# List available models.
speech models

# Show model information.
speech info haas-ja-v1.5
speech info silero-vad

# Remove obsolete models.
speech rm --old
```

Models are cached in:

```text
~/.cache/speech.cpp/models/
```

Removing obsolete models may require downloading them again after a system rollback.

## Updating the Custom Vocabulary

Edit `~/.config/haas/keywords.txt`.

Changes are applied when the next dictation session starts. No system rebuild is
required.

## Verifying Dictation

After updating, verify the following:

- Vulkan GPU acceleration
- Real-time speech recognition
- Custom vocabulary
- Toggle keybinding
- Text injection via wtype
- Microphone activity indicators
