{
  lib,
  writeShellApplication,
  nodejs_24,
  flatpak,
  pipewire,
  wireplumber,
  xdg-utils,
}:

writeShellApplication {
  name = "chikuwa-studio";

  runtimeInputs = [
    nodejs_24
    flatpak
    pipewire
    wireplumber
    xdg-utils
  ];

  text = ''
    exec node ${./chikuwa-studio.mjs} "$@"
  '';

  meta = {
    description = "Launch Chikuwa Studio and OBS with a local avatar remote";
    mainProgram = "chikuwa-studio";
    platforms = lib.platforms.linux;
  };
}
