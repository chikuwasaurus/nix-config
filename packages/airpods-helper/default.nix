{
  lib,
  rustPlatform,
  pkg-config,
  patchelf,
  dbus,
  fdk_aac,
  src,
}:

rustPlatform.buildRustPackage {
  pname = "airpods-helper";
  version = (fromTOML (builtins.readFile "${src}/Cargo.toml")).workspace.package.version;

  inherit src;

  patches = [
    ./patches/clear-ambient-capabilities.patch
  ];

  cargoLock = {
    lockFile = "${src}/Cargo.lock";
  };

  nativeBuildInputs = [
    pkg-config
    patchelf
  ];

  buildInputs = [
    dbus
  ];

  cargoBuildFlags = [
    "--workspace"
  ];

  # Make the dynamically loaded AAC-ELD decoder available at runtime.
  postFixup = ''
    patchelf --add-rpath "${lib.makeLibraryPath [ fdk_aac ]}" \
      "$out/bin/airpods-daemon"
  '';

  meta = {
    description = "Native Apple AirPods support for Linux";
    homepage = "https://github.com/superninjv/airpods-helper";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "airpods-cli";
  };
}
