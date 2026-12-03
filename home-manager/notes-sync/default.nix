{
  config,
  lib,
  pkgs,
  ...
}:

let
  homeDir = config.home.homeDirectory;

  interval = 5 * 60;
  serviceName = "notes-sync";
  launchdLabel = "local.${serviceName}";

  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;

  notesSync = pkgs.writeShellApplication {
    name = serviceName;

    runtimeInputs = with pkgs; [
      git
      coreutils
      flock
      xdg-user-dirs
    ];

    text = builtins.readFile ./notes-sync.sh;
  };
in
lib.mkMerge [
  {
    home.packages = [
      notesSync
    ];
  }

  # Linux
  (lib.mkIf isLinux {
    systemd.user.services.${serviceName} = {
      Unit = {
        Description = "Synchronize notes";
      };

      Service = {
        Type = "oneshot";
        ExecStart = lib.getExe notesSync;
      };
    };

    systemd.user.timers.${serviceName} = {
      Unit = {
        Description = "Periodically synchronize notes";
      };

      Timer = {
        OnCalendar = "*-*-* *:00/${toString (interval / 60)}:00";
        Persistent = true;
      };

      Install.WantedBy = [
        "timers.target"
      ];
    };
  })

  # macOS
  (lib.mkIf isDarwin {
    launchd.agents.${serviceName} = {
      enable = true;

      config = {
        Label = launchdLabel;

        ProgramArguments = [
          (lib.getExe notesSync)
        ];

        StartInterval = interval;
        RunAtLoad = true;

        StandardOutPath = "${homeDir}/Library/Logs/${serviceName}.log";

        StandardErrorPath = "${homeDir}/Library/Logs/${serviceName}.error.log";
      };
    };
  })
]
