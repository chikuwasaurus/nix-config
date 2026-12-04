{ username, ... }:

let
  hostname = "mac-mini";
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

  home-manager.users.${username} = {
    imports = [
      ../../home/common
      ../../home/darwin
    ];

    xdg.configFile."ghostty/platform.ghostty".text = ''
      font-size = 16
    '';
  };
}
