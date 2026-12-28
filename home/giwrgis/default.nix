{ ... }:
{
  imports = [
    ./packages.nix
    ./desktop-entries.nix
    ./theming.nix
    ./app-config.nix
    ./doom-emacs.nix
    ./dev.nix
    ./sway.nix
    ./swaywardlock.nix
    ./LogoSoft.nix
    ./waybar.nix
  ];

  home = {
    username = "giwrgis";
    homeDirectory = "/home/giwrgis";
    stateVersion = "25.11";

    sessionVariables = {
      EDITOR = "emacs";
      VISUAL = "emacs";
      BROWSER = "firefox";
    };
  };
}
