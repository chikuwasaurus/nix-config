{ inputs, pkgs, ... }:

{
  imports = [ inputs.nix-hazkey.nixosModules.hazkey ];

  # IME
  i18n.inputMethod = {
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

        (callPackage ../../packages/fcitx5-hazkey { })
      ];
    };
  };

  # Use the locally patched addon configured above.
  services.hazkey =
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
}
