{
  pkgs,
  inputs,
  username,
  ...
}:

let
  package = pkgs.callPackage ../../packages/podsd {
    src = inputs.podsd;
  };

  toggle = pkgs.callPackage ../../packages/podsd/airpods-toggle.nix {
    podsd = package;
  };

  busName = "io.github.madeitdisfar.Podsd";
in
{
  hardware.bluetooth = {
    enable = true;

    settings.General = {
      # Enable shared connections with Apple devices.
      DeviceID = "bluetooth:004C:0000:0000";

      # Enable BLE advertisement monitoring.
      Experimental = true;
    };
  };

  environment.systemPackages = [
    package
    toggle
  ];

  systemd.user.services.podsd = {
    description = "AirPods Daemon";

    wantedBy = [ "default.target" ];
    after = [ "wireplumber.service" ];

    unitConfig.ConditionUser = username;

    restartTriggers = [ package ];

    serviceConfig = {
      Type = "dbus";
      BusName = busName;
      ExecStart = "${package}/bin/podsd";
      Restart = "on-failure";
      RestartSec = 3;
    };
  };

  services.dbus.packages = [
    (pkgs.writeTextDir "share/dbus-1/services/${busName}.service" ''
      [D-BUS Service]
      Name=${busName}
      Exec=${pkgs.coreutils}/bin/false
      SystemdService=podsd.service
    '')
  ];
}
