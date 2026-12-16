{
  inputs,
  username,
  ...
}:

{
  imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

  nix-homebrew = {
    enable = true;
    user = username;
    enableRosetta = false;
    autoMigrate = true;
  };

  homebrew = {
    enable = true;
    user = username;
    onActivation.cleanup = "zap";

    taps = [
      {
        name = "stablyai/orca";
        trusted = true;
      }
    ];

    brews = [
      "container"
      "docker"
      "docker-compose"
      "mas"
      "socktainer"
    ];

    casks = [
      "anki"
      "antigravity"
      "chatgpt"
      "claude"
      "discord"
      "figma"
      "firefox"
      "flashspace"
      "ghostty"
      "google-chrome"
      "google-drive"
      "herdr-app"
      "karabiner-elements"
      "logi-options+"
      "monitorcontrol"
      "obsidian"
      "ogdesign-eagle"
      "omniwm"
      "orbstack"
      "stablyai/orca/orca"
      "pixelsnap"
      "raycast"
      "rex-app"
      "slack"
      "snapzy"
      "t3-code"
      "tabularis"
      "tailscale-app"
      "zed"
    ];

    masApps = {
      "Control Panel for Twitter" = 1668516167;
      "Control Panel for YouTube" = 6478456678;
      "Dropover" = 1355679052;
      "Eagle for Safari" = 1526651672;
      "Final Cut Pro" = 1631624924;
      "Flow" = 1423210932;
      "Keepa - Price Tracker" = 1533805339;
      "Keynote" = 361285480;
      "Kindle" = 302584613;
      "LINE" = 539883307;
      "Logic Pro" = 1615087040;
      "Motion" = 6746637149;
      "Noir" = 1592917505;
      "Numbers" = 361304891;
      "Pages" = 361309726;
      "Photomator" = 1444636541;
      "Pixelmator Pro" = 6746662575;
      "TextSniper" = 1528890965;
      "uBlock Origin Lite" = 6745342698;
      "Wappalyzer - Technology profiler" = 1520333300;
      "Xcode" = 497799835;
    };
  };
}
