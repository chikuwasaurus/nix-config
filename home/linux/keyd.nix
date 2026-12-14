{ lib, pkgs, ... }:

let
  # keyd normalizes app IDs to lowercase, replacing non-alphanumeric characters with hyphens.
  apps = [
    "firefox"
    "chatgpt"
    "dev-noctalia-*"
    "layer-noctalia-*panel"
    "tabularis"
    "md-obsidian-obsidian"
    "net-ankiweb-anki"
    "google-chrome"
    "com-ktechpit-omnidict"
  ];

  movements = {
    b = "left";
    f = "right";
    p = "up";
    n = "down";
    a = "home";
    e = "end";
    u = "pageup";
    d = "pagedown";
    h = "backspace";
    k = "macro(S-end delete)";
  };

  keys = builtins.attrNames movements;

  modifiers = {
    # "shift" = "S";
    # "alt" = "A";
    "meta" = "M";
    # "shift+alt" = "S-A";
    "shift+meta" = "S-M";
    "alt+meta" = "A-M";
    "shift+alt+meta" = "S-A-M";
  };

  # Apply Emacs-style bindings to Control alone.
  movementBindings = map (key: "control.${key} = ${movements.${key}}") keys;

  # Preserve the original modifier combinations.
  modifiedBindings = lib.concatLists (
    lib.mapAttrsToList (
      modifier: prefix: map (key: "control+${modifier}.${key} = C-${prefix}-${key}") keys
    ) modifiers
  );

  # Restore native Control shortcuts via Alt.
  altBindings = map (key: "alt.${key} = C-${key}") keys;

  bindings = movementBindings ++ modifiedBindings ++ altBindings;

  # Define application-specific bindings.
  appBindings = {
    google-chrome = [
      "control.[ = A-left"
      "control.] = A-right"
    ];
  };

  mkSection = app: "[${app}]\n" + lib.concatStringsSep "\n" (bindings ++ (appBindings.${app} or [ ]));
in
{
  xdg.configFile."keyd/app.conf".text = lib.concatStringsSep "\n\n" (map mkSection apps) + "\n";

  # Run the application mapper as a systemd user service.
  systemd.user.services.keyd-application-mapper = {
    Unit = {
      Description = "Application-specific keyd mapper";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };

    Service = {
      # Keep the process in the foreground so systemd can supervise it.
      ExecStart = "${pkgs.keyd}/bin/keyd-application-mapper";

      # Restart the mapper if it exits unexpectedly.
      Restart = "on-failure";
      RestartSec = 1;
    };

    Install.WantedBy = [
      "graphical-session.target"
    ];
  };
}
