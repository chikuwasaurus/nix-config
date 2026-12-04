{ mkDotfileLink, ... }:

{
  xdg.configFile = {
    "fcitx5".source = mkDotfileLink "fcitx5";
    "hazkey".source = mkDotfileLink "hazkey";
  };

  xdg.dataFile = {
    "fcitx5/data/QuickPhrase.mb".source = mkDotfileLink "fcitx5/data/QuickPhrase.mb";
    "fcitx5/lua/imeapi/extensions/escape-to-us.lua".source = mkDotfileLink "fcitx5/escape-to-us.lua";
  };
}
