{
  inputs,
  lib,
  pkgs,
  username,
  ...
}:

{
  imports = [
    inputs.home-manager.nixosModules.home-manager
    ../common/codex.nix
    ../common/home-manager.nix
    ../common/nix.nix
    ./desktop.nix
    ./fcitx5.nix
    ./flatpak.nix
    ./fonts.nix
    ./keyd.nix
  ];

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

  time.timeZone = "Asia/Tokyo";

  zramSwap.enable = lib.mkDefault true;

  i18n = {
    defaultLocale = "en_US.UTF-8";
    # Make the Japanese locale available for locale-sensitive applications
    # while keeping English as the system-wide default.
    extraLocales = [ "ja_JP.UTF-8/UTF-8" ];
  };

  users.users.${username} = {
    isNormalUser = true;
    uid = 1000;
    home = "/home/${username}";
    extraGroups = [ "wheel" ];
    shell = pkgs.zsh;
  };

  programs.zsh.enable = true;
  programs.vim = {
    enable = true;
    defaultEditor = true;
  };

  services = {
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
