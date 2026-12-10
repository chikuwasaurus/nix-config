{
  description = "Nix Configuration";

  nixConfig = {
    extra-substituters = [
      "https://cache.numtide.com"
      "https://helix.cachix.org"
      "https://ghostty.cachix.org"
      "https://noctalia.cachix.org"
      "https://devenv.cachix.org"
      "https://cachix.cachix.org"
      "https://yazi.cachix.org"
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "helix.cachix.org-1:ejp9KQpR1FBI2onstMQ34yogDm4OgU2ru6lIwPvuCVs="
      "ghostty.cachix.org-1:QB389yTa6gTyneehvqG58y0WnHjQOqgnA+wBnpWWxns="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
      "cachix.cachix.org-1:eWNHQldwUO7G2VkjpnjDbWwy4KQ/HNxht7H4SSoMckM="
      "yazi.cachix.org-1:Dcdz63NZKfvUCbDGngQDAZq6kOroIrFoyO064uvLh8k="
    ];
  };

  inputs = {
    # Specify the source of Home Manager and Nixpkgs.
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    llm-agents.url = "github:numtide/llm-agents.nix";
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    helix.url = "github:helix-editor/helix";
    mitos.url = "github:mitos-editor/mitos";
    ghostty.url = "github:ghostty-org/ghostty";
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter/cachix";
    umbriel.url = "github:noctalia-dev/umbriel/cachix";
    luciole.url = "github:noctalia-dev/luciole/cachix";
    nix-direnv = {
      url = "github:nix-community/nix-direnv";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    devenv.url = "github:cachix/devenv";
    speech-cpp = {
      url = "git+https://github.com/nyosegawa/speech.cpp?ref=refs/tags/v0.11.3&submodules=1";
      flake = false;
    };
    nix-hazkey = {
      url = "github:aster-void/nix-hazkey";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    yazi.url = "github:sxyazi/yazi";
    pyproject-nix = {
      url = "github:pyproject-nix/pyproject.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    uv2nix = {
      url = "github:pyproject-nix/uv2nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        pyproject-nix.follows = "pyproject-nix";
      };
    };
    pyproject-build-systems = {
      url = "github:pyproject-nix/build-system-pkgs";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        pyproject-nix.follows = "pyproject-nix";
        uv2nix.follows = "uv2nix";
      };
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nix-darwin,
      git-hooks,
      ...
    }:
    let
      mkDarwin =
        hostModule:
        nix-darwin.lib.darwinSystem {
          specialArgs = {
            inherit inputs;
            username = "kyohei";
          };
          modules = [ hostModule ];
        };

      inherit (nixpkgs) lib;

      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];

      forAllSystems = lib.genAttrs systems;
      pkgsFor = system: nixpkgs.legacyPackages.${system};
    in
    {
      packages.x86_64-linux.speech-cpp =
        nixpkgs.legacyPackages.x86_64-linux.callPackage ./packages/speech-cpp
          {
            src = inputs.speech-cpp;
          };

      nixosConfigurations.beelink = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs;
          username = "chikuwa";
        };
        modules = [ ./hosts/beelink ];
      };

      darwinConfigurations = {
        mac-mini = mkDarwin ./hosts/mac-mini;
        macbook-air = mkDarwin ./hosts/macbook-air;
      };

      # nix fmt
      formatter = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
        in
        pkgs.nixfmt-tree
      );

      # nix flake check
      checks = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
        in
        {
          git-hooks = git-hooks.lib.${system}.run {
            src = self;
            package = pkgs.prek;

            hooks = {
              nix-flake-check = {
                enable = true;
                name = "nix flake check";
                entry = toString (
                  pkgs.writeShellScript "nix-flake-check-head" ''
                    set -euo pipefail

                    repo="$(${pkgs.lib.getExe pkgs.git} rev-parse --show-toplevel)"
                    rev="$(${pkgs.lib.getExe pkgs.git} rev-parse HEAD)"

                    # Check the committed HEAD only, excluding staged, unstaged, and untracked changes.
                    exec ${pkgs.lib.getExe pkgs.nix} flake check \
                      "git+file://$repo?rev=$rev"
                  ''
                );
                pass_filenames = false;
                always_run = true;
                stages = [ "pre-push" ];
              };
            };
          };

          statix =
            pkgs.runCommand "statix-check"
              {
                src = self;
                nativeBuildInputs = [
                  pkgs.statix
                ];
              }
              ''
                statix check ${self}
                touch "$out"
              '';

          deadnix =
            pkgs.runCommand "deadnix-check"
              {
                src = self;
                nativeBuildInputs = [
                  pkgs.deadnix
                ];
              }
              ''
                deadnix --fail ${self}
                touch "$out"
              '';
        }
      );

      # nix develop
      devShells = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
          gitHooks = self.checks.${system}.git-hooks;
        in
        {
          default = pkgs.mkShellNoCC {
            inherit (gitHooks) shellHook;
            buildInputs = gitHooks.enabledPackages;

            packages = with pkgs; [
              nixfmt
              statix
              deadnix
              just
              git
            ];
          };
        }
      );
    };
}
