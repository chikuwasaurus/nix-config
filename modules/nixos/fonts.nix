{ pkgs, ... }:

{
  fonts = {
    # Disable NixOS default font packages added by the graphical desktop module via Hyprland.
    # Otherwise, fonts such as Liberation and FreeFont become available to applications.
    enableDefaultPackages = false;

    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      udev-gothic-nf
    ];

    fontconfig = {
      defaultFonts = {
        serif = [
          "Noto Serif"
          "Noto Serif CJK JP"
        ];
        sansSerif = [
          "Noto Sans"
          "Noto Sans CJK JP"
        ];
        monospace = [
          "UDEV Gothic 35NF"
          "Noto Sans Mono CJK JP"
        ];
        emoji = [
          "Noto Color Emoji"
        ];
      };

      # CSS UI generic families are not always resolved through sans-serif.
      aliases = {
        "ui-sans-serif" = {
          binding = "same";
          prefer = [
            "Noto Sans"
            "Noto Sans CJK JP"
          ];
        };

        "system-ui" = {
          binding = "same";
          prefer = [
            "Noto Sans"
            "Noto Sans CJK JP"
          ];
        };
      };
    };
  };
}
