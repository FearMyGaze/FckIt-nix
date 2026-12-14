{ ... }:
{
  programs.doom-emacs = {
    enable = true;

    # Doom configuration directory
    doomDir = ./doom.d;
  };
}
