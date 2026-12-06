{
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  pkg-config,
  gettext,
  protobuf,
  fcitx5,
}:

stdenv.mkDerivation rec {
  pname = "fcitx5-hazkey";
  version = "0.2.1";

  src = fetchFromGitHub {
    owner = "7ka-Hiira";
    repo = "hazkey";
    rev = version;
    hash = "sha256-3jS7kkGK4hlHv3B1Y03uqlDM2ewt8DcgvdaO0p4TPTY=";
  };

  patches = [
    ./patches/custom-keybindings.patch
    ./patches/allow-unhandled-keys.patch
    ./patches/preedit-cursor.patch
  ];

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    gettext
    protobuf
  ];

  buildInputs = [
    fcitx5
    protobuf
  ];

  # Build only the Fcitx5 addon.
  cmakeDir = "../fcitx5-hazkey";
}
