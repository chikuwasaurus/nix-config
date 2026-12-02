{
  writeShellApplication,
  speech-cpp,
  pipewire,
  coreutils,
  util-linux,
  wtype,
  wl-clipboard,
  libnotify,
}:

writeShellApplication {
  name = "haas-dictate";

  runtimeInputs = [
    speech-cpp
    pipewire
    coreutils
    util-linux
    wtype
    wl-clipboard
    libnotify
  ];

  text = builtins.readFile ./dictate.sh;
}
