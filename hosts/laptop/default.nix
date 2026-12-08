{ inputs, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix

    ../../modules/nixos/common.nix
    ../../modules/nixos/graphics.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/gaming.nix
    ../../modules/nixos/performance.nix
    ../../modules/nixos/hibernation.nix
  ];

  networking.hostName = "giwrgis-thinkpad";

  # Swaywardlock
  environment.systemPackages = [
    inputs.swaywardlock.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  security.pam.services.swaywardlock = {};

  # The release this installation was first created with.
  system.stateVersion = "25.11";
}
