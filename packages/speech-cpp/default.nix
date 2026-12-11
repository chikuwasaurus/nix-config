{
  lib,
  stdenv,
  cmake,
  pkg-config,
  makeWrapper,
  curl,
  vulkan-headers,
  vulkan-loader,
  shaderc,
  spirv-headers,
  spirv-tools,
  src,
}:

stdenv.mkDerivation {
  pname = "speech-cpp";
  version = "0.16.0";

  inherit src;

  nativeBuildInputs = [
    cmake
    pkg-config
    makeWrapper
    shaderc
    spirv-tools
  ];

  buildInputs = [
    vulkan-headers
    vulkan-loader
    spirv-headers
    shaderc
  ];

  cmakeFlags = [
    "-DGGML_VULKAN=ON"
    "-DGGML_NATIVE=OFF"
    "-DBUILD_SHARED_LIBS=OFF"
  ];

  # Use the Nix-managed C++ runtime.
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail \
        'add_link_options(-static-libstdc++ -static-libgcc)' \
        'add_link_options()'
  '';

  # Build only the command-line application.
  buildPhase = ''
    runHook preBuild

    cmake --build . \
      --target speech-cli \
      --parallel "$NIX_BUILD_CORES"

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 speech "$out/bin/speech"

    wrapProgram "$out/bin/speech" \
      --prefix PATH : ${lib.makeBinPath [ curl ]}

    runHook postInstall
  '';

  meta = {
    description = "Local speech inference engine with Vulkan support";
    homepage = "https://github.com/nyosegawa/speech.cpp";
    mainProgram = "speech";
    platforms = lib.platforms.linux;
  };
}
