{
  mkDotfileLink,
  pkgs,
  username,
  ...
}:

{
  imports = [ ./container.nix ];

  home = {
    homeDirectory = "/Users/${username}";

    packages = with pkgs; [
      emacs
    ];
  };

  xdg.configFile = {
    "flashspace".source = mkDotfileLink "flashspace";
    "karabiner".source = mkDotfileLink "karabiner";
    "omniwm".source = mkDotfileLink "omniwm";
    "snapzy".source = mkDotfileLink "snapzy";
  };
}
