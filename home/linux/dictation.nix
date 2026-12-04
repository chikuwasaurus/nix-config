{
  inputs,
  mkDotfileLink,
  pkgs,
  ...
}:

let
  speech-cpp = pkgs.callPackage ../../packages/speech-cpp {
    src = inputs.speech-cpp;
  };
in
{
  home.packages = [
    (pkgs.callPackage ../../packages/haas-dictate { inherit speech-cpp; })
    speech-cpp
  ];

  xdg.configFile."haas".source = mkDotfileLink "haas";
  xdg.dataFile."noctalia/plugins/haas-dictation".source =
    mkDotfileLink "noctalia/plugins/haas-dictation";
}
