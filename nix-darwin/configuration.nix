{
  pkgs,
  hostname,
  username,
  ...
}:

{
  imports = [
    ./homebrew.nix
    ../modules/codex
  ];

  # Allow unfree packages
  nixpkgs = {
    config.allowUnfree = true;
    hostPlatform = "aarch64-darwin";
  };

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      substituters = [
        "https://cache.numtide.com"
        "https://helix.cachix.org"
        "https://devenv.cachix.org"
        "https://cachix.cachix.org"
      ];
      trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        "helix.cachix.org-1:ejp9KQpR1FBI2onstMQ34yogDm4OgU2ru6lIwPvuCVs="
        "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
        "cachix.cachix.org-1:eWNHQldwUO7G2VkjpnjDbWwy4KQ/HNxht7H4SSoMckM="
      ];
      trusted-users = [
        username
      ];
    };
    gc = {
      automatic = true;
      interval = {
        Weekday = 0;
        Hour = 0;
        Minute = 0;
      };
      options = "--delete-older-than 14d";
    };
  };

  system = {
    stateVersion = 7;

    # Required when changing user settings on your Mac
    primaryUser = username;

    defaults = {
      dock = {
        autohide = true; # Automatically hide and show the Dock
        tilesize = 48; # Icon size
        show-recents = false; # Don't show recent applications
        orientation = "right"; # Dock position
        expose-group-apps = true; # Group windows by application
      };

      finder = {
        AppleShowAllExtensions = true; # Show all file extensions
        AppleShowAllFiles = true; # Show hidden files
        ShowPathbar = true; # Show path bar
        ShowStatusBar = true; # Show status bar
        FXPreferredViewStyle = "clmv"; # Column view by default
        NewWindowTarget = "Other"; # Open ~/Downloads by default
        NewWindowTargetPath = "file:///Users/${username}/Downloads"; # Open ~/Downloads by default
      };

      magicmouse = {
        MouseButtonMode = "TwoButton";
      };

      trackpad = {
        Clicking = true; # Enable tap to click
        TrackpadRightClick = true; # Enable right click (two-finger tap/click)
      };

      screencapture = {
        location = "~/Downloads";
        type = "png";
        target = "clipboard"; # Save screenshot to clipboard
      };

      ".GlobalPreferences" = {
        "com.apple.mouse.scaling" = 3.0;
      };

      # Global macOS settings
      NSGlobalDomain = {
        # Appearance
        AppleInterfaceStyle = "Dark"; # Dark mode

        # Keyboard
        KeyRepeat = 2; # Fast key repeat (1-2 is very fast)
        InitialKeyRepeat = 15; # Initial key repeat delay
        ApplePressAndHoldEnabled = false; # Repeat keys by holding down
        "com.apple.keyboard.fnState" = false; # Use F1, F2, etc. keys as standard function keys.

        # Trackpad
        "com.apple.trackpad.forceClick" = false;
        "com.apple.trackpad.scaling" = 3.0;

        # Window
        # https://github.com/nikitabobko/AeroSpace#tip-of-the-day
        NSWindowShouldDragOnGesture = true; # Move window by holding anyware

        # Disable auto-correct and substitutions
        NSAutomaticCapitalizationEnabled = false;
        NSAutomaticDashSubstitutionEnabled = false;
        NSAutomaticPeriodSubstitutionEnabled = false;
        NSAutomaticQuoteSubstitutionEnabled = false;
        NSAutomaticSpellingCorrectionEnabled = false;
      };

      CustomUserPreferences = {
        "com.apple.symbolichotkeys" = {
          AppleSymbolicHotKeys = {
            # 28 = Save picture of screen as a file (Shift + Command + 3)
            "28" = {
              enabled = false;
              value = {
                type = "standard";
                parameters = [
                  51
                  20
                  1179648
                ];
              };
            };

            # 29 = Copy picture of screen to the clipboard (Control + Shift + Command + 3)
            "29" = {
              enabled = false;
              value = {
                type = "standard";
                parameters = [
                  51
                  20
                  1441792
                ];
              };
            };

            # 30 = Save picture of selected area as a file (Shift + Command + 4)
            "30" = {
              enabled = false;
              value = {
                type = "standard";
                parameters = [
                  52
                  21
                  1179648
                ];
              };
            };

            # 31 = Copy picture of selected area to the clipboard (Control + Shift + Command + 4)
            "31" = {
              enabled = false;
              value = {
                type = "standard";
                parameters = [
                  52
                  21
                  1441792
                ];
              };
            };

            # 184 = Screenshot and recording options (Shift + Command + 5)
            "184" = {
              enabled = false;
              value = {
                type = "standard";
                parameters = [
                  53
                  23
                  1179648
                ];
              };
            };

            # 60 = Select previous input source (Ctrl + Space)
            "60" = {
              enabled = false;
              value = {
                type = "standard";
                parameters = [
                  32
                  49
                  262144
                ];
              };
            };

            # 61 = Select next source in Input menu (Ctrl + Option + Space)
            "61" = {
              enabled = false;
              value = {
                type = "standard";
                parameters = [
                  32
                  49
                  786432
                ];
              };
            };

            # Spotlight > "Show Spotlight search"
            # Shortcut: Option + Command + Space
            "64" = {
              enabled = true;
              value = {
                type = "standard";
                parameters = [
                  32 # ASCII: Space
                  49 # macOS key code: Space
                  1572864 # Command (1048576) + Option (524288) modifier mask
                ];
              };
            };

            # Spotlight > "Show Finder search window"
            "65" = {
              enabled = false;
            };
          };
        };
        "com.apple.inputmethod.Kotoeri" = {
          JIMPrefLiveConversionKey = false; # Disable Live Conversion for the Japanese input method.
          JIMPrefPredictiveCandidateKey = false; # Disable predictive candidates in the Japanese input method's candidate window.
        };
        "com.apple.finder" = {
          QuitMenuItem = true; # Allow quitting Finder; when quit, it disappears from ⌘Tab.
        };
      };

      hitoolbox.AppleFnUsageType = "Change Input Source";
    };

    # Disabled because Karabiner-Elements now owns these key remaps.
    # Avoids conflicting/double remaps for Caps Lock, Control, and Escape.
    #
    # keyboard = {
    #   enableKeyMapping = true;
    #   remapCapsLockToControl = true; # CapsLock -> Control
    #   userKeyMapping = [
    #     # Left Control -> Escape
    #     {
    #       HIDKeyboardModifierMappingSrc = 30064771296; # 0x7000000E0 = Left Control
    #       HIDKeyboardModifierMappingDst = 30064771113; # 0x700000029 = Escape
    #     }
    #   ];
    # };
  };

  fonts = {
    packages = with pkgs; [
      udev-gothic-nf
    ];
  };

  security.pam.services.sudo_local = {
    touchIdAuth = true;
    watchIdAuth = true;
  };

  services.openssh.enable = true;

  # Define the user's home directory for nix-darwin/home-manager.
  # https://nix-community.github.io/home-manager/index.xhtml#sec-install-nix-darwin-module
  users.users.${username} = {
    home = "/Users/${username}";
  };

  networking = {
    computerName = hostname;
    hostName = hostname;
    localHostName = hostname;
  };
}
