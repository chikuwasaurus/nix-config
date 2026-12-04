{
  inputs,
  pkgs,
  username,
  ...
}:

{
  imports = [
    ./desktop.nix
    ./dictation.nix
    ./fcitx5.nix
    ./firefox.nix
    ./keyd.nix
  ];

  home = {
    homeDirectory = "/home/${username}";

    # Packages that should be installed to the user profile.
    packages =
      with pkgs;
      [
        # GTK 3/4 Applications theme
        # See: https://docs.noctalia.dev/noctalia/templates/official/gtk-qt/?section=gtk-34-applications#gtk-34-applications
        adw-gtk3
        nwg-look
        # Qt Applications theme
        # See: https://docs.noctalia.dev/noctalia/templates/official/gtk-qt/?section=qt-applications#qt-applications
        qt6Packages.qt6ct

        bubblewrap # Sandbox for Codex
        emacs-pgtk
        glib
        goldendict-ng
        gtk3
        podman-compose
        wl-clipboard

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
