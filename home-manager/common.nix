{
  inputs,
  config,
  pkgs,
  username,
  ...
}:

let
  nixConfigPath = "${config.xdg.userDirs.projects}/nix-config";
  mkLink = path: config.lib.file.mkOutOfStoreSymlink "${nixConfigPath}/home-manager/${path}";
in
{
  imports = [
    ./notes-sync
  ];

  home = {
    # Home Manager needs a bit of information about you and the paths it should
    # manage.
    inherit username;

    # This value determines the Home Manager release that your configuration is
    # compatible with. This helps avoid breakage when a new Home Manager release
    # introduces backwards incompatible changes.
    #
    # You should not change this value, even if you update Home Manager. If you do
    # want to update the value, then make sure to first check the Home Manager
    # release notes.
    stateVersion = "26.11"; # Please read the comment before changing.

    # Home Manager can also manage your environment variables through
    # 'home.sessionVariables'. These will be explicitly sourced when using a
    # shell provided by Home Manager. If you don't want to manage your shell
    # through Home Manager then you have to manually source 'hm-session-vars.sh'
    # located at either
    #
    #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
    #
    # or
    #
    #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
    #
    # or
    #
    #  /etc/profiles/per-user/${username}/etc/profile.d/hm-session-vars.sh
    #
    sessionVariables = {
      EDITOR = "ms";
      VISUAL = "ms";
      DOCKER_CONFIG = "${config.xdg.configHome}/docker";
    };

    sessionPath = [
      # "$HOME/.local/bin"
      "${config.xdg.configHome}/emacs/bin"
    ];

    # The home.packages option allows you to install Nix packages into your
    # environment.
    packages =
      with pkgs;
      [
        # # Adds the 'hello' command to your environment. It prints a friendly
        # # "Hello, world!" when run.
        # pkgs.hello

        # # It is sometimes useful to fine-tune packages, for example, by applying
        # # overrides. You can do that directly here, just don't forget the
        # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
        # # fonts?
        # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

        # # You can also create simple shell scripts directly inside your
        # # configuration. For example, this adds a command 'my-hello' to your
        # # environment:
        # (pkgs.writeShellScriptBin "my-hello" ''
        #   echo "Hello, ${config.home.username}!"
        # '')

        atuin
        bash-language-server
        bat
        btop
        bun
        carapace
        codebook
        coreutils
        curl
        delta
        deno
        inputs.devenv.packages.${pkgs.stdenv.hostPlatform.system}.default
        difftastic
        dnsutils
        doggo
        duf
        dust
        eza
        fastfetch
        fd
        findutils
        fish
        fzf
        gawk
        gh
        ghq
        git
        git-wt
        gnugrep
        gnused
        gnutar
        go
        gomi
        gping
        # helix
        hyperfine
        jq
        jujutsu
        jjui
        just
        just-lsp
        lazydocker
        lazygit
        less
        lua
        lua-language-server
        markdown-oxide
        marksman
        mdcat
        inputs.mitos.packages.${pkgs.stdenv.hostPlatform.system}.default
        mo-viewer
        nixd # Nix LSP
        nixfmt # Nix formatter
        nodejs_24
        nushell
        oha
        pnpm
        procs
        qpdf
        racket
        ripgrep
        rumdl
        scooter
        sd
        sheldon
        shellcheck
        shfmt
        starship
        tlrc
        tombi
        tree
        uv
        vscode-json-languageserver
        xh
        yazi
        yq-go
        zoxide
        zsh
        zstd
      ]
      ++ (with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
        claude-code
        codex
        herdr
        hunk
        terminal-browser
        tuicr
      ])
      ++ map (path: pkgs.callPackage path { }) [
        ../packages/journal
        ../packages/ns
        ../packages/yanki
      ];

    # Home Manager is pretty good at managing dotfiles. The primary way to manage
    # plain files is through 'home.file'.
    file = {
      ".codex/AGENTS.md".source = mkLink "codex/AGENTS.md";
      ".codex/review.config.toml".source = mkLink "codex/review.config.toml";
      ".ssh".source = mkLink "ssh";
      ".zshenv".source = mkLink "zsh/.zshenv";

      # # Building this configuration will create a copy of 'dotfiles/screenrc' in
      # # the Nix store. Activating the configuration will then make '~/.screenrc' a
      # # symlink to the Nix store copy.
      # ".screenrc".source = dotfiles/screenrc;

      # # You can also set the file content immediately.
      # ".gradle/gradle.properties".text = ''
      #   org.gradle.console=verbose
      #   org.gradle.daemon.idletimeout=3600000
      # '';
    };
  };

  programs = {
    # Let Home Manager install and manage itself.
    # home-manager.enable = true;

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
  };

  xdg = {
    # Whether to enable management of XDG base directories.
    # https://nix-community.github.io/home-manager/options.xhtml#opt-xdg.enable
    enable = true;

    # ~/.config
    configFile = {
      "atuin".source = mkLink "atuin";
      "bat".source = mkLink "bat";
      "bottom".source = mkLink "bottom";
      "btop".source = mkLink "btop";
      "delta".source = mkLink "delta";
      "doom".source = mkLink "doom";
      "eza".source = mkLink "eza";
      "gh".source = mkLink "gh";
      "ghostty/config.ghostty".source = mkLink "ghostty/config.ghostty";
      "git/config".source = mkLink "git/config";
      "git/ignore".source = mkLink "git/ignore";
      "gomi".source = mkLink "gomi";
      "helix".source = mkLink "helix";
      "herdr".source = mkLink "herdr";
      "herdr-app".source = mkLink "herdr-app";
      "hunk".source = mkLink "hunk";
      "lazygit".source = mkLink "lazygit";
      "mdcat".source = mkLink "mdcat";
      "mitos".source = mkLink "mitos";
      "nushell".source = mkLink "nushell";
      "rumdl".source = mkLink "rumdl";
      "scooter".source = mkLink "scooter";
      "sheldon".source = mkLink "sheldon";
      "starship.toml".source = mkLink "starship/starship.toml";
      "tabularis".source = mkLink "tabularis";
      "terminal-browser".source = mkLink "terminal-browser";
      "yazi".source = mkLink "yazi";
      "zed".source = mkLink "zed";
      "zsh".source = mkLink "zsh";
      "zsh-abbr".source = mkLink "zsh-abbr";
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
