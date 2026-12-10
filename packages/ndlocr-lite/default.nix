{
  lib,
  pkgs,
  inputs,
}:

let
  inherit (inputs)
    uv2nix
    pyproject-nix
    pyproject-build-systems
    ;

  workspace = uv2nix.lib.workspace.loadWorkspace {
    workspaceRoot = ./.;
  };

  overlay = workspace.mkPyprojectOverlay {
    sourcePreference = "wheel";
  };

  pythonSet =
    (pkgs.callPackage pyproject-nix.build.packages {
      python = pkgs.python312;
    }).overrideScope
      (
        lib.composeManyExtensions [
          pyproject-build-systems.overlays.wheel
          overlay
        ]
      );

  venv = pythonSet.mkVirtualEnv "ndlocr-lite-env" {
    ndlocr-lite = [ ];
  };

  inherit (pkgs.callPackages pyproject-nix.build.util { })
    mkApplication
    ;
in
(mkApplication {
  inherit venv;
  package = pythonSet.ndlocr-lite;
}).overrideAttrs
  (old: {
    passthru = (old.passthru or { }) // {
      inherit venv;
    };
  })
