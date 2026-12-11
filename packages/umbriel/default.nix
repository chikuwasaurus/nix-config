{
  umbriel,
  wlroots_0_20,
}:

umbriel.override {
  wlroots_0_20 = wlroots_0_20.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [
      ./patches/wlroots-xwayland-keymap.patch
    ];
  });
}
