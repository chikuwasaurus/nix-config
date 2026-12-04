{ mkDotfileLink, ... }:

{
  home.file.".zshenv".source = mkDotfileLink "zsh/.zshenv";

  xdg.configFile = {
    "nushell".source = mkDotfileLink "nushell";
    "sheldon".source = mkDotfileLink "sheldon";
    "starship.toml".source = mkDotfileLink "starship/starship.toml";
    "zsh".source = mkDotfileLink "zsh";
    "zsh-abbr".source = mkDotfileLink "zsh-abbr";
  };
}
