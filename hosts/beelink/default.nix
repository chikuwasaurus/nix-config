{
  inputs,
  pkgs,
  username,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    inputs.disko.nixosModules.disko
    inputs.home-manager.nixosModules.home-manager
    ../../modules/common/codex.nix
    ../../modules/common/home-manager.nix
    ../../modules/common/nix.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/fcitx5.nix
    ../../modules/nixos/flatpak.nix
    ../../modules/nixos/fonts.nix
    ../../modules/nixos/keyd.nix
  ];

  home-manager.users.${username}.imports = [
    ../../home/common
    ../../home/linux
  ];

  # Preserve compatibility with the initial NixOS installation.
  system.stateVersion = "26.11";

  nix = {
    settings = {
      trusted-users = [ username ];
      extra-substituters = [
        "https://cache.numtide.com"
        "https://helix.cachix.org"
        "https://ghostty.cachix.org"
        "https://noctalia.cachix.org"
        "https://devenv.cachix.org"
        "https://cachix.cachix.org"
      ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        "helix.cachix.org-1:ejp9KQpR1FBI2onstMQ34yogDm4OgU2ru6lIwPvuCVs="
        "ghostty.cachix.org-1:QB389yTa6gTyneehvqG58y0WnHjQOqgnA+wBnpWWxns="
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
        "cachix.cachix.org-1:eWNHQldwUO7G2VkjpnjDbWwy4KQ/HNxht7H4SSoMckM="
      ];
    };
    gc.dates = "weekly";
  };

  # Use the systemd-boot EFI boot loader.
  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
  };

  zramSwap.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Tokyo";

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_US.UTF-8";
    # Make the Japanese locale available for locale-sensitive applications
    # while keeping English as the system-wide default.
    extraLocales = [
      "ja_JP.UTF-8/UTF-8"
    ];
  };

  users.users.${username} = {
    isNormalUser = true;
    uid = 1000;
    home = "/home/${username}";
    extraGroups = [
      "wheel" # Enable ‘sudo’ for the user.
      "input" # Allow the user to access devices under /dev/input.
      "keyd" # Allow the application mapper to communicate with keyd.
      "ydotool" # Allow the user to control the mouse via ydotool.
    ];
    packages = [ ];
    shell = pkgs.zsh;
  };

  programs.zsh.enable = true;
  programs.vim = {
    enable = true;
    defaultEditor = true;
  };

  networking.hostName = "beelink";

  services = {
    # Manage the Studio Display's Thunderbolt connection and backlight.
    hardware.bolt.enable = true;
    udev.packages = [ pkgs.asdbctl ];

    openssh.enable = true;
    tailscale.enable = true;
  };

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings = {
      dns_enabled = true;
    };
  };
}
