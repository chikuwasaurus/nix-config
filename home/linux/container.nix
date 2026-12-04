{ pkgs, ... }:

{
  home = {
    packages = [ pkgs.podman-compose ];

    sessionVariables = {
      DOCKER_HOST = "unix://$XDG_RUNTIME_DIR/podman/podman.sock";
      PODMAN_COMPOSE_PROVIDER = "${pkgs.podman-compose}/bin/podman-compose";
    };
  };
}
