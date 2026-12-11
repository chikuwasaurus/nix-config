# Umbriel

Custom Umbriel package with a patched wlroots dependency.

## Patches

### `wlroots-xwayland-keymap.patch`

Fixes Unicode text injection into XWayland applications, including voice
dictation through `haas-dictate`.

#### Symptoms

Voice dictation in XWayland applications such as ChatGPT produces sequential
digits instead of the recognized text.

For example, dictating `こんにちは` produces `12345`.

The same issue can be reproduced with `wtype`:

```sh
wtype "こんにちは"
```

Native Wayland applications are unaffected.

#### Root cause

Since libxkbcommon 1.12.0, unused XKB compatibility entries are discarded during
keymap serialization by default.

This can result in an empty compatibility map that XWayland cannot load
correctly, causing virtual keyboard events to be interpreted using an incorrect
keymap.

#### Fix

Use `xkb_keymap_get_as_string2()` with `XKB_KEYMAP_SERIALIZE_KEEP_UNUSED` in
wlroots to preserve compatibility entries during serialization.

#### Tested versions

- Umbriel 1.0.0
- wlroots 0.20.2
- libxkbcommon 1.13.2

#### References

- [gamescope#2311](https://github.com/ValveSoftware/gamescope/issues/2311)

Remove this patch once an upstream fix is available.
