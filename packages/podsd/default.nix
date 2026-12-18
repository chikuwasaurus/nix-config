{
  lib,
  rustPlatform,
  pkg-config,
  dbus,
  libpulseaudio,
  src,
}:

rustPlatform.buildRustPackage {
  pname = "podsd";
  version = (fromTOML (builtins.readFile "${src}/Cargo.toml")).package.version;

  inherit src;

  patches = [
    ./patches/connect-on-play.patch
  ];

  cargoLock = {
    lockFile = "${src}/Cargo.lock";
  };

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    dbus
    libpulseaudio
  ];

  meta = {
    description = "AirPods daemon for Linux with a D-Bus API";
    homepage = "https://github.com/madeitdisfar/podsd";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    mainProgram = "podsctl";
  };
}
