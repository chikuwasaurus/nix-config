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
    ./keyd.nix
    ./omnidict.nix
    ./rclone.nix
    ./screen-ocr.nix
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
        libnotify
        mpv
        swayimg
        tdf
        wl-clipboard
      ]
      ++ (with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
        antigravity-hub
        chatgpt
        claude-desktop
        herdr-app
        herdr-core
        orca
        t3code-desktop
      ]);
  };

  programs = {
    firefox = {
      enable = true;

      profiles.default = {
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

    google-chrome = {
      enable = true;
    };

    zed-editor.enable = true;
  };
}
