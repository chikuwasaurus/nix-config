# Show available recipes.
default:
    @just --list

# Enter the dev shell
dev:
    nix develop

# Run format
fmt:
    nix fmt

# Run checks
check:
    nix flake check -L

# Build and apply NixOS system and Home Manager changes
nixos:
    sudo nixos-rebuild switch --flake .

# Update inputs and apply the NixOS configuration
nixos-update:
    nix flake update
    sudo nixos-rebuild switch --flake .
    flatpak update

# Build and apply macOS system and Home Manager changes
darwin:
    sudo darwin-rebuild switch --flake .

# Update inputs and apply the nix-darwin configuration
darwin-update:
    nix flake update
    sudo darwin-rebuild switch --flake .
    brew upgrade

# Apply Home Manager inside Apple container
container:
    home-manager switch --flake .#kyohei@apple-container -b backup

# Update all flake inputs
update:
    nix flake update

# Update nixpkgs and llm-agents
pkgs:
    nix flake update nixpkgs llm-agents

# Update only llm-agents, then apply changes
ai:
    nix flake update llm-agents

# List installed packages from all package managers
packages: packages-system packages-home packages-brew packages-flatpak

# List all installed packages including Nix runtime dependencies
packages-all: packages-closure packages-brew packages-flatpak

# List installed Nix system packages
packages-system:
    @nix-store -q --references /run/current-system/sw \
        | cut -d- -f2- | sort -u

# List installed Home Manager packages
packages-home:
    @nix-store -q --references \
        "$(nix-store -q --references /etc/profiles/per-user/$USER)" \
        | cut -d- -f2- | sort -u

# List the full Nix runtime closure
packages-closure:
    @nix-store -q --requisites \
        /run/current-system \
        /etc/profiles/per-user/$USER \
        | cut -d- -f2- | sort -u

# List installed Homebrew formulae and casks
packages-brew:
    @if command -v brew >/dev/null 2>&1; then \
        brew list --formula --versions && \
        brew list --cask --versions; \
    fi

# List installed Flatpak applications and runtimes
packages-flatpak:
    @if command -v flatpak >/dev/null 2>&1; then \
        flatpak list --columns=application,version,branch,installation; \
    fi
