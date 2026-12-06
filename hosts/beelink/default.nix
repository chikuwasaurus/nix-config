{
  inputs,
  username,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    inputs.disko.nixosModules.disko
    ../../modules/nixos
    ../../modules/nixos/studio-display.nix
  ];

  # Preserve compatibility with the initial NixOS installation.
  system.stateVersion = "26.11";

  networking.hostName = "beelink";

  # Use the systemd-boot EFI boot loader.
  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
  };

  hardware.graphics.enable = true;

  home-manager.users.${username}.imports = [
    ../../home/common
    ../../home/linux
  ];
}
