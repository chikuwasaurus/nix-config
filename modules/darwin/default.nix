{
  inputs,
  pkgs,
  username,
  ...
}:

{
  imports = [
    inputs.home-manager.darwinModules.home-manager
    ../common/codex.nix
    ../common/home-manager.nix
    ../common/nix.nix
    ./defaults.nix
    ./homebrew.nix
    ./nix.nix
  ];

  # Required when changing system-managed user defaults.
  system.primaryUser = username;

  fonts = {
    packages = with pkgs; [
      udev-gothic-nf
    ];
  };

  security.pam.services.sudo_local = {
    touchIdAuth = true;
    watchIdAuth = true;
  };

  services.openssh.enable = true;

  # Define the user's home directory for nix-darwin/home-manager.
  # https://nix-community.github.io/home-manager/index.xhtml#sec-install-nix-darwin-module
  users.users.${username} = {
    home = "/Users/${username}";
  };
}
