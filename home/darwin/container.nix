{
  config,
  mkDotfileLink,
  osConfig,
  ...
}:

let
  brewPrefix = osConfig.homebrew.prefix;
in
{
  home.sessionVariables.DOCKER_HOST = "unix://${brewPrefix}/var/run/socktainer/.socktainer/container.sock";

  xdg.configFile = {
    "container".source = mkDotfileLink "container";
    # Symlink the entire plugin directory to automatically discover Homebrew-installed
    # Docker CLI plugins while keeping config.json writable by Docker.
    "docker/cli-plugins".source =
      config.lib.file.mkOutOfStoreSymlink "${brewPrefix}/lib/docker/cli-plugins";
  };
}
