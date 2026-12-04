{
  config,
  mkDotfileLink,
  osConfig,
  pkgs,
  username,
  ...
}:

let
  brewPrefix = osConfig.homebrew.prefix;
in
{
  home = {
    homeDirectory = "/Users/${username}";

    packages = with pkgs; [
      emacs
    ];

    sessionVariables = {
      DOCKER_HOST = "unix://${brewPrefix}/var/run/socktainer/.socktainer/container.sock";
    };
  };

  xdg.configFile = {
    "container".source = mkDotfileLink "container";
    # Symlink the entire plugin directory to automatically discover Homebrew-installed
    # Docker CLI plugins while keeping config.json writable by Docker.
    "docker/cli-plugins".source =
      config.lib.file.mkOutOfStoreSymlink "${brewPrefix}/lib/docker/cli-plugins";
    "flashspace".source = mkDotfileLink "flashspace";
    "karabiner".source = mkDotfileLink "karabiner";
    "omniwm".source = mkDotfileLink "omniwm";
    "snapzy".source = mkDotfileLink "snapzy";
  };
}
