{ lib, username, ... }:

{
  nix = {
    settings = {
      substituters = [
        "https://cache.numtide.com"
        "https://helix.cachix.org"
        "https://devenv.cachix.org"
        "https://cachix.cachix.org"
        "https://yazi.cachix.org"
      ];
      # Keep the explicit entries ahead of nix-darwin's built-in defaults.
      trusted-users = lib.mkBefore [ username ];
      trusted-public-keys = lib.mkBefore [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        "helix.cachix.org-1:ejp9KQpR1FBI2onstMQ34yogDm4OgU2ru6lIwPvuCVs="
        "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
        "cachix.cachix.org-1:eWNHQldwUO7G2VkjpnjDbWwy4KQ/HNxht7H4SSoMckM="
        "yazi.cachix.org-1:Dcdz63NZKfvUCbDGngQDAZq6kOroIrFoyO064uvLh8k="
      ];
    };
    gc = {
      interval = {
        Weekday = 0;
        Hour = 0;
        Minute = 0;
      };
    };
  };
}
