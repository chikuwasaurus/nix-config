{
  inputs,
  pkgs,
  username,
  ...
}:

{
  imports = [
    ./container.nix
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
        bubblewrap # Sandbox for Codex
        emacs-pgtk
        glib
        mpv
        swayimg
        tdf
        wl-clipboard
      ]
      ++ (with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
        # (chatgpt.override {
        #   commandLineArgs = "--ozone-platform=wayland";
        # })
        chatgpt
        claude-desktop
        herdr-app
        herdr-core
        orca
        t3code-desktop
      ]);
  };

  programs = {
    ghostty = {
      enable = true;
      package = inputs.ghostty.packages.${pkgs.stdenv.hostPlatform.system}.default;
    };

    zed-editor.enable = true;
  };
}
