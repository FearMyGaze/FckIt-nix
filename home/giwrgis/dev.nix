{ ... }:
{
  # Editor environment
  home.sessionVariables = {
    ZED_ALLOW_ROOT = "true";
  };

  # Development environment
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # Language/tool management
  programs.uv.enable = true;

  # AI tooling
  programs.opencode.enable = true;
}
