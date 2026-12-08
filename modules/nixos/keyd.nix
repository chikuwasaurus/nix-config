{
  config,
  lib,
  pkgs,
  username,
  ...
}:

{
  # The Home Manager application mapper uses this group to access the IPC socket.
  users.groups.keyd = { };

  users.users.${username}.extraGroups = lib.mkAfter [
    "input" # Allow the user to access devices under /dev/input.
    "keyd" # Allow the application mapper to communicate with keyd.
    "ydotool" # Allow the user to control the mouse via ydotool.
  ];

  nixpkgs.overlays = [
    (import ../../overlays/keyd)
  ];

  environment.systemPackages = with pkgs; [
    evtest # Identify and read keyboard input devices.
    config.services.keyd.package # Make the keyd CLI tools available system-wide.
  ];

  programs.ydotool.enable = true;

  services.udev.extraRules = ''
    # Create a stable device path for keyd's virtual keyboard.
    SUBSYSTEM=="input", KERNEL=="event*", ATTRS{name}=="keyd virtual keyboard", GROUP="input", MODE="0660", SYMLINK+="input/by-id/keyd-virtual-keyboard"
  '';

  # Enable a key remapping daemon.
  services.keyd = {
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
}
