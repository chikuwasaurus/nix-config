{
  config,
  inputs,
  lib,
  mkDotfileLink,
  pkgs,
  ...
}:

{
  home = {
    packages = with pkgs; [
      # GTK 3/4 Applications theme
      # See: https://docs.noctalia.dev/noctalia/templates/official/gtk-qt/?section=gtk-34-applications#gtk-34-applications
      adw-gtk3
      nwg-look
      # Qt Applications theme
      # See: https://docs.noctalia.dev/noctalia/templates/official/gtk-qt/?section=qt-applications#qt-applications
      qt6Packages.qt6ct

      gtk3 # Provides gtk-launch for Umbriel keybindings.

      xrdb # Load X11 resources for HiDPI scaling under XWayland.

      # Noctalia region OCR
      grim
      slurp
      (tesseract.override {
        enableLanguages = [
          "jpn"
          "eng"
        ];
      })
    ];

    pointerCursor = {
      enable = true;
      package = pkgs.adwaita-icon-theme;
      name = "Adwaita";
      size = 24;
    };

    file."${config.xdg.userDirs.pictures}/Wallpapers/noctalia-wallpaper.png".source =
      mkDotfileLink "noctalia/noctalia-wallpaper.png";
  };

  xdg = {
    configFile = {
      "hypr".source = mkDotfileLink "hypr";
      "luciole".source = mkDotfileLink "luciole";
      "noctalia".source = mkDotfileLink "noctalia";
      "nwg-look".source = mkDotfileLink "nwg-look";
      "qt6ct".source = mkDotfileLink "qt6ct";
      "umbriel".source = mkDotfileLink "umbriel";
      # https://wiki.hypr.land/Nix/Hyprland-on-Home-Manager/#nixos-uwsm
      "uwsm/env".source = "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";
    };

    dataFile =
      let
        journal = pkgs.callPackage ../../packages/journal { };
        # Preserve upstream desktop entries and assign distinct Wayland app IDs
        # to TUI applications for correct taskbar icons in Noctalia.
        mkDesktopEntry =
          package: name: appId:
          pkgs.runCommand "${name}.desktop" { } ''
            sed -E \
              -e '/^StartupWMClass=/d' \
              -e 's/^\[Desktop Entry\]$/&\nStartupWMClass=${appId}/' \
              -e 's/^Terminal=.*/Terminal=false/' \
              -e 's|^Exec=|Exec=${lib.getExe pkgs.ghostty} --class=${appId} -e |' \
              ${package}/share/applications/${name}.desktop > "$out"
          '';
      in
      {
        "applications/yazi.desktop".source = mkDesktopEntry pkgs.yazi "yazi" "local.yazi";
        "applications/btop.desktop".source = mkDesktopEntry pkgs.btop "btop" "local.btop";
        "applications/Mitos.desktop".source =
          mkDesktopEntry inputs.mitos.packages.${pkgs.stdenv.hostPlatform.system}.default "Mitos"
            "local.mitos";
        "applications/journal.desktop".source = mkDesktopEntry journal "journal" "local.journal";
      };

    mimeApps = {
      enable = true;
      defaultApplicationPackages = [
        inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
        pkgs.loupe
        inputs.mitos.packages.${pkgs.stdenv.hostPlatform.system}.default
        pkgs.firefox
      ];
    };
  };

  systemd.user.sessionVariables = {
    # Set the Qt platform theme for systemd user services such as XDG portals.
    QT_QPA_PLATFORMTHEME = "qt6ct";
  };

  # Generate ~/.Xresources with X11 DPI settings.
  # Keep the DPI in sync with the display scale configured in [output]
  # in dotfiles/umbriel/config.toml (96 DPI * 2.0 = 192 DPI).
  xresources.properties = {
    # Prevent undersized Fcitx5 candidate windows under XWayland.
    "Xft.dpi" = 192;
  };
}
