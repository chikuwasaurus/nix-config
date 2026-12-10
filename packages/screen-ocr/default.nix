{
  lib,
  writeShellApplication,
  grim,
  slurp,
  curl,
  wl-clipboard,
  libnotify,
}:

writeShellApplication {
  name = "screen-ocr";

  runtimeInputs = [
    grim
    slurp
    curl
    wl-clipboard
    libnotify
  ];

  text = builtins.readFile ./screen-ocr.sh;

  meta = {
    description = "Capture and recognize text from a screen region";
    mainProgram = "screen-ocr";
    platforms = lib.platforms.linux;
  };
}
