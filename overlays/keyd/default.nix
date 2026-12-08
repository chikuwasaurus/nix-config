_final: prev: {
  # The upstream application mapper only tracks toplevel window focus
  # and does not handle layer-shell keyboard focus on Umbriel.
  #
  # As a result, Noctalia's launcher inherits the application-specific
  # key mappings of the previously focused window.
  #
  # This patch adds an Umbriel IPC backend that prioritizes focused
  # layer surfaces over toplevel windows.
  #
  # Remove this overlay once upstream supports layer-shell focus
  # on Umbriel.
  keyd = prev.keyd.override {
    fetchFromGitHub =
      args:
      prev.applyPatches {
        name = "keyd-patched-source";
        src = prev.fetchFromGitHub args;

        patches = [
          ./patches/umbriel.patch
        ];
      };
  };
}
