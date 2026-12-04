{
  config,
  username,
  ...
}:

let
  homeConfig = config.home-manager.users.${username};
  nixConfigPath = "${homeConfig.xdg.userDirs.projects}/nix-config";
in
{
  # Link to the shared Codex configuration for live editing without rebuilding.
  # Restart Codex to apply configuration changes.
  # User-level settings take precedence over system-level defaults.
  environment.etc."codex/config.toml".source = "${nixConfigPath}/dotfiles/codex/config.toml";
}
