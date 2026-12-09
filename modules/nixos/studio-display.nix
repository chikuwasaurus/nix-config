{ pkgs, ... }:

{
  hardware.sensor.iio.enable = true;

  services = {
    hardware.bolt.enable = true;
    udev.packages = [ pkgs.asdbctl ];
  };

  environment.systemPackages = [ pkgs.asdbctl ];
}
