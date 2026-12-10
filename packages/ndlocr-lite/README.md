# NDLOCR-Lite

A lightweight OCR engine for Japanese and English text, packaged with [uv2nix](https://github.com/pyproject-nix/uv2nix).

Python dependencies are locked in `uv.lock` and managed by Nix.

## Updating

Run the following commands from the repository root.

```sh
cd packages/ndlocr-lite

# Update NDLOCR-Lite to the desired version.
uv add --no-sync "ndlocr-lite==<version>"
```

Replace `<version>` with the desired version.

This updates both `pyproject.toml` and `uv.lock`.

Rebuild the Nix configuration and verify that OCR works before committing the changes.

## Updating dependencies

To update Python dependencies without changing the pinned NDLOCR-Lite version:

```sh
uv lock --upgrade
```

## Models

OCR models are downloaded automatically on the first run and cached locally.
They are managed by NDLOCR-Lite rather than Nix.

## Upstream

- [GitHub](https://github.com/ndl-lab/ndlocr-lite)
- [PyPI](https://pypi.org/project/ndlocr-lite/)
