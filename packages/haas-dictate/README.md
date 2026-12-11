# Haas Dictation

## Updating speech.cpp

1. Update the release tag in `flake.nix`.

2. Update `version` in `packages/speech-cpp/default.nix`.

3. Update the flake input.

   ```sh
   nix flake update speech-cpp
   ```

4. Rebuild the Beelink configuration.

   ```sh
   sudo nixos-rebuild switch --flake .#beelink
   ```

5. Verify the installed package.

   ```sh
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
speech pull haas-ja-v1.0 silero-vad
```

If a new model is released under a different name, update the model name in `dictate.sh`.

## Managing Models

```sh
# List available models.
speech models

# Show model information.
speech info haas-ja-v1.0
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
