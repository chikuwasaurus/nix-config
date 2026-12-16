{
  lib,
  google-chrome,
  writeShellScriptBin,
  makeDesktopItem,
  symlinkJoin,
}:

let
  pname = "apple-podcasts";

  launcher = writeShellScriptBin pname ''
    exec ${lib.getExe google-chrome} \
      --user-data-dir="''${XDG_CONFIG_HOME:-$HOME/.config}/${pname}" \
      --app=https://podcasts.apple.com/jp/home?l=en "$@"
  '';

  desktopItem = makeDesktopItem {
    name = pname;
    desktopName = "Apple Podcasts";
    comment = "Listen to Apple Podcasts";
    exec = "${launcher}/bin/${pname}";
    icon = pname;
    startupWMClass = "chrome-podcasts.apple.com__-Default";
    terminal = false;
    categories = [
      "AudioVideo"
      "Audio"
    ];
  };
in
symlinkJoin {
  name = pname;

  paths = [
    launcher
    desktopItem
  ];

  postBuild = ''
    install -Dm644 ${./icon.svg} \
      "$out/share/icons/hicolor/scalable/apps/${pname}.svg"
  '';

  meta = {
    description = "Apple Podcasts web app";
    homepage = "https://podcasts.apple.com/";
    mainProgram = pname;
    platforms = lib.platforms.linux;
  };
}
