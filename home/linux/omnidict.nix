{ pkgs, ... }:

{
  systemd.user.services.omnidict = {
    Unit = {
      Description = "OmniDict";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };

    Service = {
      ExecStart = "${pkgs.flatpak}/bin/flatpak run com.ktechpit.omnidict --background";
      Restart = "on-failure";
      RestartSec = 3;
    };

    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };
}
