{ config, ... }:

let
  repository = "${config.xdg.userDirs.projects}/nix-config";
in
{
  _module.args.mkDotfileLink =
    path: config.lib.file.mkOutOfStoreSymlink "${repository}/dotfiles/${path}";
}
