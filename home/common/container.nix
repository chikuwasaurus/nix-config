{ config, pkgs, ... }:

{
  home = {
    packages = [ pkgs.lazydocker ];
    sessionVariables.DOCKER_CONFIG = "${config.xdg.configHome}/docker";
  };
}
