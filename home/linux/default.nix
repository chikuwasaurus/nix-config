{
  inputs,
  pkgs,
  username,
  ...
}:

{
  imports = [
    ./desktop.nix
    ./fcitx5.nix
    ./firefox.nix
    ./keyd.nix
  ];

  home = {
    homeDirectory = "/home/${username}";

    # Packages that should be installed to the user profile.
    packages =
      let
        speech-cpp = pkgs.callPackage ../../packages/speech-cpp {
          src = inputs.speech-cpp;
        };
        haas-dictate = pkgs.callPackage ../../packages/haas-dictate {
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

        # Dictation
        haas-dictate
        speech-cpp

        # OCR
        grim
        slurp
        (tesseract.override {
          enableLanguages = [
            "eng"
            "jpn"
          ];
        })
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
  };
}
