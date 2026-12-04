{ username, ... }:

let
  hostname = "macbook-air";
in
{
  imports = [ ../../modules/darwin ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 7;

  networking = {
    computerName = hostname;
    hostName = hostname;
    localHostName = hostname;
  };

  home-manager.users.${username}.imports = [
    ../../home/common
    ../../home/darwin
  ];
}
