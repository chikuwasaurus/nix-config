{
  inputs,
  username,
  pkgs,
  config,
  ...
}:

let
  system = pkgs.stdenv.hostPlatform.system;
  umbrielPkgs = inputs.umbriel.inputs.nixpkgs.legacyPackages.${system};

  umbriel = import ../../packages/umbriel {
    umbriel = inputs.umbriel.packages.${system}.default;
    inherit (umbrielPkgs) wlroots_0_20;
  };
in
{
  imports = [
    inputs.noctalia.nixosModules.default
    inputs.noctalia-greeter.nixosModules.default
    inputs.umbriel.nixosModules.default
    inputs.luciole.nixosModules.default
  ];

  programs = {
    hyprland = {
      enable = true;
      withUWSM = true;
    };

    umbriel = {
      enable = true;
      package = umbriel;
    };

    luciole.enable = true;

    noctalia = {
      enable = true;
      # Enables NetworkManager, Bluetooth, UPower, and a power profile service.
      recommendedServices.enable = true;
      systemd.enable = true;
    };

    # Install GPU Screen Recorder with the required security wrappers.
    gpu-screen-recorder.enable = true;
  };

  hardware.bluetooth.enable = true;

  services = {
    # Enable power profile management.
    power-profiles-daemon.enable = true;

    # Expose battery level, charging state, and AC power information.
    upower.enable = true;

    # Enable keyring.
    gnome.gnome-keyring.enable = true;

    # Keep AccountsService enabled for greeter avatars.
    accounts-daemon.enable = true;

    # The module enables Polkit and the pkexec wrapper.
    displayManager.noctalia-greeter = {
      enable = true;
      settings = {
        session = {
          default = "Umbriel";
        };
        idle = {
          timeout = 300;
        };
        keyboard = {
          layout = "us";
        };
      };
      passwordless-sync-users = [ username ];
    };

    # The Luciole module installs the application system-wide.
    # Enable GVfs separately for Trash and network locations;
    # Luciole’s modules do not enable it automatically.
    # Optional DNS-SD discovery also needs services.avahi.enable = true.
    gvfs.enable = true;
    avahi.enable = true;
  };

  # Umbriel's NixOS module generates a portal config that shadows the
  # package-provided config, preventing Luciole from being auto-selected.
  xdg.portal.config.umbriel."org.freedesktop.impl.portal.FileChooser" = [
    "luciole"
    "gtk"
  ];

  # Expose Qt plugins from Nix profiles to the login environment.
  environment.profileRelativeSessionVariables.QT_PLUGIN_PATH = [
    "/${pkgs.qt6.qtbase.qtPluginPrefix}"
  ];

  # Forward Bluetooth media controls to MPRIS players.
  systemd.user.services.mpris-proxy = {
    description = "Bluetooth MPRIS Proxy";

    wantedBy = [ "default.target" ];

    unitConfig.ConditionUser = username;

    serviceConfig = {
      ExecStart = "${config.hardware.bluetooth.package}/bin/mpris-proxy";
      Restart = "on-failure";
    };
  };
}
