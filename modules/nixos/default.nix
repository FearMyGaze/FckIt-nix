{ ... }:
{
  imports = [
    ./boot.nix

    ./hardware/gpu-intel.nix
    ./hardware/power.nix

    ./system.nix
  ];
}
