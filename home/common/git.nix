{ mkDotfileLink, pkgs, ... }:

{
  xdg.configFile = {
    "git/config".source = mkDotfileLink "git/config";
    "git/ignore".source = mkDotfileLink "git/ignore";
    "git/config.platform".text =
      if pkgs.stdenv.hostPlatform.isDarwin then
        ''
          [credential]
              helper =
              helper = osxkeychain
        ''
      else
        ''
          [credential]
              helper =
              helper = ! gh auth git-credential
        '';
  };
}
