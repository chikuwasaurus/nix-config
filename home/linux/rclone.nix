{ config, pkgs, ... }:

let
  mountPoint = "${config.home.homeDirectory}/Cloud/GoogleDrive";
in
{
  home.packages = [ pkgs.rclone ];

  systemd.user.services.rclone-google-drive = {
    Unit = {
      Description = "Mount Google Drive";
      After = [ "network-online.target" ];
    };

    Service = {
      Type = "notify";

      Environment = "PATH=/run/wrappers/bin:/run/current-system/sw/bin";

      ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p ${mountPoint}";

      ExecStart = ''
        ${pkgs.rclone}/bin/rclone mount google-drive: ${mountPoint} \
          --vfs-cache-mode full \
          --vfs-cache-max-size 8G \
          --vfs-cache-max-age 168h
      '';

      # Clean up stale FUSE mounts after termination.
      ExecStopPost = "-/run/wrappers/bin/fusermount3 -uz ${mountPoint}";

      Restart = "on-failure";
      RestartSec = 10;
    };

    Install.WantedBy = [ "default.target" ];
  };
}
