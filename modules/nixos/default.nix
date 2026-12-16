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
    # ./airpods-helper.nix
    ./desktop.nix
    ./fcitx5.nix
    ./flatpak.nix
    ./fonts.nix
    ./keyd.nix
    ./nix.nix
    ./networking.nix
    ./podsd.nix
    ./yubikey.nix
  ];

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

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings = {
      dns_enabled = true;
    };
  };
}
