{
  username,
  ...
}:

{
  nixpkgs.overlays = [
    (final: prev: {
      librepods = prev.librepods.overrideAttrs (old: {
        # TODO: Remove once upstream fixes single-instance handling.
        # Reuse the systemd-managed instance to avoid duplicate tray icons.
        postInstall = (old.postInstall or "") + ''
          substituteInPlace \
            "$out/share/applications/me.kavishdevar.librepods.desktop" \
            --replace-fail "Exec=librepods" "Exec=librepods-ctl reopen"
        '';
      });
    })
  ];

  programs.librepods.enable = true;

  users.users.${username}.extraGroups = [
    "librepods"
  ];

  systemd.user.services.librepods = {
    description = "LibrePods";

    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];

    unitConfig = {
      ConditionGroup = "librepods";
    };

    serviceConfig = {
      ExecStart = "/run/wrappers/bin/librepods --hide";
      Restart = "on-failure";
      RestartSec = 3;
    };
  };
}
