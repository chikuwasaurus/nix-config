{ pkgs, ... }:

{
  services = {
    hardware.bolt.enable = true;
    udev.packages = [ pkgs.asdbctl ];
  };

  environment.systemPackages = [ pkgs.asdbctl ];
}
