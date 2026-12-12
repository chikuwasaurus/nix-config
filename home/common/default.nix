{
  config,
  inputs,
  mkDotfileLink,
  pkgs,
  username,
  ...
}:

{
  imports = [
    ../default.nix
    ./container.nix
    ./git.nix
    ./notes-sync
    ./shell.nix
  ];

  home = {
    inherit username;
    # Preserve compatibility with existing Home Manager state.
    stateVersion = "26.11";

    sessionVariables = {
      EDITOR = "ms";
      VISUAL = "ms";
    };

    sessionPath = [
      "${config.xdg.configHome}/emacs/bin"
    ];

    packages = import ./packages.nix { inherit inputs pkgs; };

    file = {
      ".agents/skills".source = mkDotfileLink "agents/skills";
      ".codex/AGENTS.md".source = mkDotfileLink "codex/AGENTS.md";
      ".codex/review.config.toml".source = mkDotfileLink "codex/review.config.toml";
      # Link only the configuration file to keep SSH credentials
      # and runtime state outside the repository.
      ".ssh/config".source = mkDotfileLink "ssh/config";
    };
  };

  programs = {
    direnv = {
      enable = true;
      nix-direnv = {
        enable = true;
        package = inputs.nix-direnv.packages.${pkgs.stdenv.hostPlatform.system}.default;
      };
    };

    helix = {
      enable = true;
      package = inputs.helix.packages.${pkgs.stdenv.hostPlatform.system}.default;
    };

    yazi = {
      enable = true;
      package = inputs.yazi.packages.${pkgs.stdenv.hostPlatform.system}.default;
    };
  };

  xdg = {
    enable = true;

    configFile = {
      "atuin".source = mkDotfileLink "atuin";
      "bat".source = mkDotfileLink "bat";
      "bottom".source = mkDotfileLink "bottom";
      "btop".source = mkDotfileLink "btop";
      "delta".source = mkDotfileLink "delta";
      "doom".source = mkDotfileLink "doom";
      "eza".source = mkDotfileLink "eza";
      "gh".source = mkDotfileLink "gh";
      "ghostty/config.ghostty".source = mkDotfileLink "ghostty/config.ghostty";
      "gomi".source = mkDotfileLink "gomi";
      "helix".source = mkDotfileLink "helix";
      "herdr".source = mkDotfileLink "herdr";
      "herdr-app".source = mkDotfileLink "herdr-app";
      "hunk".source = mkDotfileLink "hunk";
      "lazygit".source = mkDotfileLink "lazygit";
      "mdcat".source = mkDotfileLink "mdcat";
      "mitos".source = mkDotfileLink "mitos";
      "rumdl".source = mkDotfileLink "rumdl";
      "scooter".source = mkDotfileLink "scooter";
      "tabularis".source = mkDotfileLink "tabularis";
      "terminal-browser".source = mkDotfileLink "terminal-browser";
      "yazi".source = mkDotfileLink "yazi";
      "zed".source = mkDotfileLink "zed";
    };

    userDirs = {
      enable = true;
      createDirectories = true;

      publicShare = null;
      templates = null;

      videos = "${config.home.homeDirectory}/${
        if pkgs.stdenv.hostPlatform.isDarwin then "Movies" else "Videos"
      }";

      extraConfig = {
        SCREENSHOTS = "${config.xdg.userDirs.pictures}/Screenshots";
      };
    };
  };
}
