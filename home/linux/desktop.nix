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

      (callPackage ../../packages/window-terminate {
        umbriel = inputs.umbriel.packages.${pkgs.stdenv.hostPlatform.system}.default;
      })
      (callPackage ../../packages/apple-podcasts { })
      (callPackage ../../packages/chikuwa-studio { })
    ];

    pointerCursor = {
      enable = true;
      package = pkgs.adwaita-icon-theme;
      name = "Adwaita";
      size = 24;
    };

    file."${config.xdg.userDirs.pictures}/Wallpapers/noctalia-wallpaper.png".source =
      mkDotfileLink "noctalia/noctalia-wallpaper.png";

    # Work around hardcoded tool lookup paths in the Noctalia File Search plugin.
    file = {
      ".local/bin/rg".source = "${pkgs.ripgrep}/bin/rg";
      ".local/bin/ncdu".source = "${pkgs.ncdu}/bin/ncdu";
      ".local/bin/jq".source = "${pkgs.jq}/bin/jq";
      ".local/bin/nice".source = "${pkgs.coreutils}/bin/nice";
      ".local/bin/timeout".source = "${pkgs.coreutils}/bin/timeout";
      ".local/bin/find".source = "${pkgs.findutils}/bin/find";
      ".local/bin/pkill".source = "${pkgs.procps}/bin/pkill";
    };
  };

  xdg = {
    configFile = {
      "hypr".source = mkDotfileLink "hypr";
      "luciole".source = mkDotfileLink "luciole";
      "noctalia".source = mkDotfileLink "noctalia";
      "nwg-look".source = mkDotfileLink "nwg-look";
      "podsd/config.json".source = mkDotfileLink "podsd/config.json";
      "qt6ct".source = mkDotfileLink "qt6ct";
      "umbriel".source = mkDotfileLink "umbriel";
      # https://wiki.hypr.land/Nix/Hyprland-on-Home-Manager/#nixos-uwsm
      "uwsm/env".source = "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";
    };

    dataFile =
      let
        ghostty = inputs.ghostty.packages.${pkgs.stdenv.hostPlatform.system}.default;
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
              -e 's|^Exec=|Exec=${lib.getExe ghostty} --class=${appId} -e |' \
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
      # Nix packages
      defaultApplicationPackages = [
        inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
        inputs.mitos.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];

      # Include both the MIME types declared by Flatpak apps and their canonical names.
      defaultApplications =
        lib.genAttrs [
          "text/markdown"
        ] (_: "Mitos.desktop")
        // lib.genAttrs [
          "text/html"
          "application/xhtml+xml"
          "x-scheme-handler/http"
          "x-scheme-handler/https"
        ] (_: "google-chrome.desktop")
        // lib.genAttrs [
          "image/apng"
          "image/avif"
          "image/bmp"
          "image/gif"
          "image/heic"
          "image/heif"
          "image/jp2"
          "image/jpeg"
          "image/jxl"
          "image/png"
          "image/qoi"
          "image/svg+xml"
          "image/svg+xml-compressed"
          "image/tiff"
          "image/vnd.microsoft.icon"
          "image/vnd.ms-dds"
          "image/webp"
          "image/x-dds"
          "image/x-exr"
          "image/x-jp2-codestream"
          "image/x-portable-anymap"
          "image/x-portable-bitmap"
          "image/x-portable-graymap"
          "image/x-portable-pixmap"
          "image/x-qoi"
          "image/x-tga"
          "image/x-win-bitmap"
          "image/x-xbitmap"
          "image/x-xpixmap"
        ] (_: "org.gnome.Loupe.desktop")
        // lib.genAttrs [
          "application/vnd.ms-asf"
          "audio/x-ms-asx"
          "video/3gp"
          "video/3gpp"
          "video/3gpp2"
          "video/divx"
          "video/dv"
          "video/fli"
          "video/flv"
          "video/matroska"
          "video/mp2t"
          "video/mp4"
          "video/mp4v-es"
          "video/mpeg"
          "video/mpeg-system"
          "video/msvideo"
          "video/ogg"
          "video/quicktime"
          "video/vivo"
          "video/vnd.avi"
          "video/vnd.divx"
          "video/vnd.mpegurl"
          "video/vnd.rn-realvideo"
          "video/vnd.vivo"
          "video/webm"
          "video/x-anim"
          "video/x-avi"
          "video/x-flc"
          "video/x-fli"
          "video/x-flic"
          "video/x-flv"
          "video/x-m4v"
          "video/x-matroska"
          "video/x-mjpeg"
          "video/x-mpeg"
          "video/x-mpeg2"
          "video/x-ms-asf"
          "video/x-ms-asf-plugin"
          "video/x-ms-asx"
          "video/x-ms-wm"
          "video/x-ms-wmv"
          "video/x-ms-wvx"
          "video/x-msvideo"
          "video/x-nsv"
          "video/x-ogm+ogg"
          "video/x-theora"
          "video/x-theora+ogg"
        ] (_: "org.gnome.Showtime.desktop")
        // lib.genAttrs [
          "audio/aac"
          "audio/flac"
          "audio/mp2"
          "audio/mp4"
          "audio/mpeg"
          "audio/vnd.wave"
          "audio/wav"
          "audio/x-aac"
          "audio/x-aiff"
          "audio/x-ape"
          "audio/x-flac"
          "audio/x-m4a"
          "audio/x-m4b"
          "audio/x-mp1"
          "audio/x-mp2"
          "audio/x-mp3"
          "audio/x-mpeg"
          "audio/x-mpegurl"
          "audio/x-mpg"
          "audio/x-opus+ogg"
          "audio/x-pn-aiff"
          "audio/x-pn-au"
          "audio/x-pn-wav"
          "audio/x-speex"
          "audio/x-vorbis"
          "audio/x-vorbis+ogg"
          "audio/x-wavpack"
        ] (_: "org.gnome.Decibels.desktop")
        // {
          "application/pdf" = "org.gnome.Papers.desktop";
          "application/epub+zip" = "com.github.johnfactotum.Foliate.desktop";
        };
    };

    terminal-exec = {
      enable = true;
      settings.default = [
        "com.mitchellh.ghostty.desktop"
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
