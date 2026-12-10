{
  lib,
  writeShellApplication,
  ndlocr-lite,
}:

writeShellApplication {
  name = "ndlocr-lite-daemon";

  text = ''
    exec ${ndlocr-lite.venv}/bin/python -u ${./daemon.py}
  '';

  meta = {
    description = "Persistent OCR service for NDLOCR-Lite";
    mainProgram = "ndlocr-lite-daemon";
    platforms = lib.platforms.linux;
  };
}
