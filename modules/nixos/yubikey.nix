{ pkgs, ... }:

{
  # Enable FIDO2 security key access.
  services.udev.packages = [
    pkgs.libfido2
  ];

  # Enable PC/SC support for YubiKey Manager.
  services.pcscd.enable = true;

  environment.systemPackages = with pkgs; [
    yubikey-manager
    yubioath-flutter
    libfido2
    pam_u2f
  ];

  security.pam = {
    u2f.settings = {
      # Keep the authorization mapping outside the public repository
      # and the Nix store. See README.md for enrollment instructions.
      authfile = "/etc/u2f_keys";
      cue = true;
      cue_prompt = "🔑 Touch your security key to continue.";
      pinverification = 0;
      userpresence = 1;
    };

    services.sudo.u2f = {
      enable = true;
      control = "sufficient";
    };
  };

  programs.yubikey-touch-detector = {
    enable = true;
    libnotify = true;
  };
}
