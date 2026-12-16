{
  config,
  pkgs,
  inputs,
  username,
  ...
}:

let
  package = pkgs.callPackage ../../packages/airpods-helper {
    src = inputs.airpods-helper;
  };

  executable = "${config.security.wrapperDir}/airpods-daemon";
in
{
  hardware.bluetooth.enable = true;

  environment.systemPackages = [
    package
    pkgs.libcap
  ];

  users.groups.airpods = { };

  users.users.${username}.extraGroups = [
    "airpods"
  ];

  security.wrappers.airpods-daemon = {
    source = "${package}/bin/airpods-daemon";
    owner = "root";
    group = "airpods";
    permissions = "0510";
    capabilities = "cap_net_raw,cap_net_admin+eip";
  };

  systemd.user.services.airpods-daemon = {
    description = "AirPods Helper Daemon";

    wantedBy = [ "default.target" ];
    after = [ "dbus.service" ];

    restartTriggers = [ package ];

    # Start only for authorized users.
    unitConfig.ConditionGroup = "airpods";

    path = with pkgs; [
      pipewire
      wireplumber
      pulseaudio
    ];

    serviceConfig = {
      Type = "simple";
      ExecStart = executable;
      Restart = "on-failure";
      RestartSec = 5;
    };
  };

  services.dbus.packages = [
    (pkgs.writeTextDir "share/dbus-1/services/org.costa.AirPods.service" ''
      [D-BUS Service]
      Name=org.costa.AirPods
      Exec=${executable}
      SystemdService=airpods-daemon.service
    '')
  ];
}
