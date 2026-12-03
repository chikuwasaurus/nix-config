# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  inputs,
  config,
  lib,
  pkgs,
  username,
  hostname,
  ...
}:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./disko.nix
    ./flatpak.nix
    ../modules/codex
  ];

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      extra-substituters = [
        "https://cache.numtide.com"
        "https://helix.cachix.org"
        "https://ghostty.cachix.org"
        "https://noctalia.cachix.org"
        "https://devenv.cachix.org"
        "https://cachix.cachix.org"
      ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        "helix.cachix.org-1:ejp9KQpR1FBI2onstMQ34yogDm4OgU2ru6lIwPvuCVs="
        "ghostty.cachix.org-1:QB389yTa6gTyneehvqG58y0WnHjQOqgnA+wBnpWWxns="
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
        "cachix.cachix.org-1:eWNHQldwUO7G2VkjpnjDbWwy4KQ/HNxht7H4SSoMckM="
      ];
      trusted-users = [
        username
      ];
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  # Allow unfree packages
  nixpkgs = {
    config.allowUnfree = true;
  };

  # Use the systemd-boot EFI boot loader.
  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
  };

  zramSwap.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Tokyo";

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_US.UTF-8";
    # Make the Japanese locale available for locale-sensitive applications
    # while keeping English as the system-wide default.
    extraLocales = [
      "ja_JP.UTF-8/UTF-8"
    ];

    # IME
    inputMethod = {
      enable = true;
      type = "fcitx5";

      fcitx5 = {
        waylandFrontend = true;

        addons = with pkgs; [
          fcitx5-mozc-ut
          fcitx5-gtk
          fcitx5-lua

          # Install Catppuccin themes with rounded corners
          (catppuccin-fcitx5.override {
            withRoundedCorners = true;
          })

          (callPackage ../packages/fcitx5-hazkey { })
        ];
      };
    };
  };

  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  users = {
    groups = {
      # Create a group that can access the keyd IPC socket.
      "keyd" = { };
    };

    # Define a user account. Don't forget to set a password with ‘passwd’.
    users.${username} = {
      isNormalUser = true;
      uid = 1000;
      home = "/home/${username}";
      extraGroups = [
        "wheel" # Enable ‘sudo’ for the user.
        "input" # Allow the user to access devices under /dev/input.
        "keyd" # Allow the application mapper to communicate with keyd.
        "ydotool" # Allow the user to control the mouse via ydotool.
      ];
      packages = [ ];
      shell = pkgs.zsh;
    };

    users.migration-admin = {
      isNormalUser = true;
      extraGroups = [
        "wheel" # Enable ‘sudo’ for the user.
        "input" # Allow the user to access devices under /dev/input.
        "keyd" # Allow the application mapper to communicate with keyd.
        "ydotool" # Allow the user to control the mouse via ydotool.
      ];
      shell = pkgs.zsh;
    };
  };

  programs = {
    hyprland = {
      enable = true;
      withUWSM = true;
    };

    zsh = {
      enable = true;
      # loginShellInit = ''
      #   if uwsm check may-start; then
      #     exec uwsm start hyprland.desktop
      #   fi
      # '';
    };

    umbriel.enable = true;

    luciole.enable = true;

    noctalia = {
      enable = true;
      # Enables NetworkManager, Bluetooth, UPower, and a power profile service.
      recommendedServices.enable = true;
      systemd.enable = true;
    };

    ydotool = {
      enable = true;
    };

    # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    vim = {
      enable = true;
      defaultEditor = true;
    };

    # Install GPU Screen Recorder with the required security wrappers.
    gpu-screen-recorder.enable = true;

    # Some programs need SUID wrappers, can be configured further or are
    # started in user sessions.
    # programs.mtr.enable = true;
    # programs.gnupg.agent = {
    #   enable = true;
    #   enableSSHSupport = true;
    # };
  };

  # security.pam.services.login.enableGnomeKeyring = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    evtest # Identify and read keyboard input devices.
    config.services.keyd.package # Make the keyd CLI tools available system-wide.
  ];

  networking = {
    # Define your hostname.
    hostName = hostname;

    # Configure network connections interactively with nmcli or nmtui.
    networkmanager.enable = true;

    # Configure network proxy if necessary
    # networking.proxy.default = "http://user:password@proxy:port/";
    # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

    # Open ports in the firewall.
    # networking.firewall.allowedTCPPorts = [ ... ];
    # networking.firewall.allowedUDPPorts = [ ... ];
    # Or disable the firewall altogether.
    # networking.firewall.enable = false;
  };

  # Enable the BlueZ Bluetooth stack.
  hardware.bluetooth.enable = true;

  # List services that you want to enable:
  services = {
    # Enable power profile management.
    power-profiles-daemon.enable = true;

    # Expose battery level, charging state, and AC power information.
    upower.enable = true;

    # Enable keyring.
    gnome.gnome-keyring.enable = true;

    udev = {
      packages = [
        pkgs.asdbctl # https://github.com/juliuszint/asdbctl/blob/main/rules.d/20-asd-backlight.rules
      ];

      extraRules = ''
        # Create a stable device path for keyd's virtual keyboard.
        SUBSYSTEM=="input", KERNEL=="event*", ATTRS{name}=="keyd virtual keyboard", GROUP="input", MODE="0660", SYMLINK+="input/by-id/keyd-virtual-keyboard"
      '';
    };

    # Enable the OpenSSH daemon.
    openssh.enable = true;

    # Enable tailscale client daemon.
    tailscale.enable = true;

    # Enable a key remapping daemon.
    keyd = {
      enable = true;

      keyboards = {
        default = {
          ids = [ "*" ];

          settings = {
            main = {
              # Use Caps Lock as Control while held.
              capslock = "layer(control)";
              # capslock = "overload(control, esc)";

              # Use rightalt (altgr) as alt.
              rightalt = "layer(alt)";

              # Use the Control keys as Escape.
              leftcontrol = "esc";
              rightcontrol = "esc";

              # Tap Right Command for Fcitx5; hold for Meta shortcuts.
              rightmeta = "overload(meta, rightmeta)";

              # Tap Tab normally; hold it to activate Tab controls.
              tab = "overload(tab, tab)";
            };

            control = {
              h = "backspace";
              # Send Escape when Ctrl+semicolon is pressed.
              semicolon = "esc";
            };

            meta = {
              c = "C-insert";
              v = "S-insert";
              x = "C-x";
            };

            tab = {
              # Move the pointer by 30 units per keypress.
              # h = "command(${pkgs.ydotool}/bin/ydotool mousemove -- -30 0)";
              # j = "command(${pkgs.ydotool}/bin/ydotool mousemove -- 0 30)";
              # k = "command(${pkgs.ydotool}/bin/ydotool mousemove -- 0 -30)";
              # l = "command(${pkgs.ydotool}/bin/ydotool mousemove -- 30 0)";

              # Left-click while Tab is held.
              space = "leftmouse";

              # Emacs-style arrow keys while Tab is held.
              h = "backspace";
              k = "macro(S-end delete)";
              b = "left";
              n = "down";
              p = "up";
              f = "right";
              a = "home";
              e = "end";
              u = "pageup";
              d = "pagedown";
              semicolon = "esc";
            };
          };

          extraConfig = ''
            # Preserve the original shortcuts when Ctrl+H is combined with
            # additional modifiers. Only Ctrl+H should act as Backspace.
            [control+shift]
            h = C-S-h

            [control+alt]
            h = C-A-h

            [control+meta]
            h = C-M-h
            c = M-C-c
            v = M-C-v
            x = M-C-x

            [control+shift+alt]
            h = C-S-A-h

            [control+shift+meta]
            h = C-S-M-h

            [control+alt+meta]
            h = C-A-M-h

            [control+shift+alt+meta]
            h = C-S-A-M-h

            [tab+shift]
            # Right-click when Tab and Shift are held.
            space = rightmouse
          '';
        };
      };
    };

    # Enable boltd to manage the Thunderbolt connection to the Studio Display.
    hardware.bolt.enable = true;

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
    # Optional DNS-SD discovery also needs services.avahi.enable = true;.
    gvfs.enable = true;
    avahi.enable = true;

    # Install fcitx5-hazkey addon automatically.
    hazkey =
      let
        system = pkgs.stdenv.hostPlatform.system;
        hazkey = inputs.nix-hazkey.packages.${system};
      in
      {
        enable = true;
        server.package = hazkey.hazkey-server.override {
          enableVulkan = true;
        };
        installFcitx5Addon = false;
      };

    # services.getty.autologinUser = username;

    # Enable the X11 windowing system.
    # services.xserver.enable = true;

    # Configure keymap in X11
    # services.xserver.xkb.layout = "us";
    # services.xserver.xkb.options = "eurosign:e,caps:escape";

    # Enable CUPS to print documents.
    # services.printing.enable = true;

    # Enable sound.
    # services.pulseaudio.enable = true;
    # OR
    # services.pipewire = {
    #   enable = true;
    #   pulse.enable = true;
    # };

    # Enable touchpad support (enabled default in most desktopManager).
    # services.libinput.enable = true;
  };

  # Umbriel's NixOS module generates a portal config that shadows the
  # package-provided config, preventing Luciole from being auto-selected.
  xdg.portal.config.umbriel."org.freedesktop.impl.portal.FileChooser" = [
    "luciole"
    "gtk"
  ];

  systemd.services.keyd = {
    # Allow keyd to switch its effective group to the keyd group.
    # see: https://github.com/NixOS/nixpkgs/issues/290161
    serviceConfig.CapabilityBoundingSet = lib.mkAfter [
      "CAP_SETGID"
    ];

    # Set the ydotool socket path for keyd mouse commands.
    environment = {
      YDOTOOL_SOCKET = "/run/ydotoold/socket";
    };
  };

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  fonts = {
    # Disable NixOS default font packages added by the graphical desktop module via Hyprland.
    # Otherwise, fonts such as Liberation and FreeFont become available to applications.
    enableDefaultPackages = false;

    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      udev-gothic-nf
    ];

    fontconfig = {
      defaultFonts = {
        serif = [
          "Noto Serif"
          "Noto Serif CJK JP"
        ];
        sansSerif = [
          "Noto Sans"
          "Noto Sans CJK JP"
        ];
        monospace = [
          "UDEV Gothic 35NF"
          "Noto Sans Mono CJK JP"
        ];
        emoji = [
          "Noto Color Emoji"
        ];
      };

      # CSS UI generic families are not always resolved through sans-serif.
      aliases = {
        "ui-sans-serif" = {
          binding = "same";
          prefer = [
            "Noto Sans"
            "Noto Sans CJK JP"
          ];
        };

        "system-ui" = {
          binding = "same";
          prefer = [
            "Noto Sans"
            "Noto Sans CJK JP"
          ];
        };
      };
    };
  };

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings = {
      dns_enabled = true;
    };
  };
}
