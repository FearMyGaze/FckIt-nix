{ ... }:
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

  networking.hostName = "giwrgis-laptop";

  # The release this installation was first created with. Do not bump this
  # after upgrades; see `system.stateVersion` in the NixOS manual.
  system.stateVersion = "25.11";
}
