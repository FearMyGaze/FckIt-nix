{ ... }:
{
  imports = [
    ./hardware-configuration.nix

    ../../modules/nixos
  ];

  networking.hostName = "giwrgis-thinkpad";

  # The release this installation was first created with.
  system.stateVersion = "25.11";
}
