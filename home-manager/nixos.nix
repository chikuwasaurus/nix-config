{
  inputs,
  config,
  pkgs,
  lib,
  username,
  ...
}:

let
  nixConfigPath = "${config.xdg.userDirs.projects}/nix-config";
  mkLink = path: config.lib.file.mkOutOfStoreSymlink "${nixConfigPath}/home-manager/${path}";
in
{
  imports = [
    ./keyd-app
  ];

  home = {
    homeDirectory = "/home/${username}";

    pointerCursor = {
      enable = true;
      package = pkgs.adwaita-icon-theme;
      name = "Adwaita";
      size = 24;
    };

    # Packages that should be installed to the user profile.
    packages =
      let
        speech-cpp = pkgs.callPackage ../packages/speech-cpp {
          src = inputs.speech-cpp;
        };
        haas-dictate = pkgs.callPackage ../packages/haas-dictate {
          inherit speech-cpp;
        };
      in
      with pkgs;
      [
        # GTK 3/4 Applications theme
        # See: https://docs.noctalia.dev/noctalia/templates/official/gtk-qt/?section=gtk-34-applications#gtk-34-applications
        adw-gtk3
        nwg-look
        # Qt Applications theme
        # See: https://docs.noctalia.dev/noctalia/templates/official/gtk-qt/?section=qt-applications#qt-applications
        qt6Packages.qt6ct

        asdbctl
        bubblewrap # Sandbox for Codex
        emacs-pgtk
        glib
        goldendict-ng
        gtk3
        podman-compose
        wl-clipboard

        haas-dictate
        speech-cpp
      ]
      ++ (with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
        (chatgpt.override {
          commandLineArgs = "--ozone-platform=wayland";
        })
        claude-desktop
        herdr-app
        herdr-core
        orca
        t3code-desktop
      ]);

    sessionVariables = {
      DOCKER_HOST = "unix://$XDG_RUNTIME_DIR/podman/podman.sock";
      PODMAN_COMPOSE_PROVIDER = "${pkgs.podman-compose}/bin/podman-compose";
    };

    file = {
      "${config.xdg.userDirs.pictures}/Wallpapers/noctalia-wallpaper.png".source =
        mkLink "noctalia/noctalia-wallpaper.png";
    };
  };

  programs = {
    firefox = {
      enable = true;

      profiles.default = {
        id = 0;
        isDefault = true;
        settings = {
          # Enable experimental PWA-style taskbar tabs.
          "browser.taskbarTabs.enabled" = true;
        };
      };
    };

    ghostty = {
      enable = true;
      package = inputs.ghostty.packages.${pkgs.stdenv.hostPlatform.system}.default;
    };

    zed-editor = {
      enable = true;
    };
  };

  xdg = {
    configFile = {
      "fcitx5".source = mkLink "fcitx5";
      "git/config.platform".text = ''
        [credential]
            helper =
            helper = ! gh auth git-credential
      '';
      "haas".source = mkLink "haas";
      "hazkey".source = mkLink "hazkey";
      "hypr".source = mkLink "hypr";
      "luciole".source = mkLink "luciole";
      "noctalia".source = mkLink "noctalia";
      "nwg-look".source = mkLink "nwg-look";
      "qt6ct".source = mkLink "qt6ct";
      "umbriel".source = mkLink "umbriel";
      # https://wiki.hypr.land/Nix/Hyprland-on-Home-Manager/#nixos-uwsm
      "uwsm/env".source = "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";
    };

    dataFile =
      let
        journal = pkgs.callPackage ../packages/journal { };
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
        "fcitx5/data/QuickPhrase.mb".source = mkLink "fcitx5/data/QuickPhrase.mb";
        "fcitx5/lua/imeapi/extensions/escape-to-us.lua".source = mkLink "fcitx5/escape-to-us.lua";
        "noctalia/plugins/haas-dictation".source = mkLink "noctalia/plugins/haas-dictation";
      };

    # List available Desktop Entry IDs (Zsh).
    # ```
    # for dir in ${(s.:.)XDG_DATA_DIRS} "${XDG_DATA_HOME:-$HOME/.local/share}"; do
    #   find "$dir/applications" -name '*.desktop' -printf '%f\n' 2>/dev/null
    # done | sort -u
    # ```
    mimeApps = {
      enable = true;
      defaultApplications = {
        "text/plain" = "Mitos.desktop";
        "text/html" = "firefox.desktop";
        "x-scheme-handler/http" = "firefox.desktop";
        "x-scheme-handler/https" = "firefox.desktop";
      };
    };
  };

  systemd.user = {
    # Run the application mapper as a systemd user service.
    services.keyd-application-mapper = {
      Unit = {
        Description = "Application-specific keyd mapper";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };

      Service = {
        # Keep the process in the foreground so systemd can supervise it.
        ExecStart = "${pkgs.keyd}/bin/keyd-application-mapper";

        # Restart the mapper if it exits unexpectedly.
        Restart = "on-failure";
        RestartSec = 1;
      };

      Install.WantedBy = [
        "graphical-session.target"
      ];
    };

    sessionVariables = {
      # Set the Qt platform theme for systemd user services such as XDG portals.
      QT_QPA_PLATFORMTHEME = "qt6ct";
    };
  };
}
