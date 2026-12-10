{
  lib,
  pkgs,
  inputs,
  ...
}:

let
  inherit (pkgs) callPackage;

  ndlocr-lite = callPackage ../../packages/ndlocr-lite {
    inherit inputs;
  };

  ndlocr-lite-daemon = callPackage ../../packages/ndlocr-lite-daemon {
    inherit ndlocr-lite;
  };

  screen-ocr = callPackage ../../packages/screen-ocr { };
in
{
  home.packages = [
    screen-ocr
  ];

  systemd.user.sockets.ndlocr-lite = {
    Unit = {
      Description = "NDLOCR-Lite socket";
    };

    Socket = {
      ListenStream = "%t/ndlocr-lite.sock";
      SocketMode = "0600";
      RemoveOnStop = true;
    };

    Install.WantedBy = [ "sockets.target" ];
  };

  systemd.user.services.ndlocr-lite = {
    Unit = {
      Description = "NDLOCR-Lite OCR service";
      Requires = [ "ndlocr-lite.socket" ];
      After = [ "ndlocr-lite.socket" ];
    };

    Service = {
      Type = "exec";
      ExecStart = lib.getExe ndlocr-lite-daemon;
      Restart = "on-failure";
      RestartSec = 2;
      UMask = "0077";

      Environment = [
        "MALLOC_ARENA_MAX=2"
      ];

    };

    Install.WantedBy = [ "default.target" ];
  };
}
