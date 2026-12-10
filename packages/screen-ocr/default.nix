{
  lib,
  writeShellApplication,
  ndlocr-lite,
  grim,
  slurp,
  wl-clipboard,
  libnotify,
}:

writeShellApplication {
  name = "screen-ocr";

  runtimeInputs = [
    ndlocr-lite
    grim
    slurp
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
