{ ... }:
{
  boot.loader = {
    efi.canTouchEfiVariables = true;

    limine = {
      enable = true;
      efiSupport = true;
      maxGenerations = 5;
    };
  };

  boot.kernelParams = [
    "quiet"
    "udev.log_level=3"
  ];

  boot.tmp.cleanOnBoot = true;
}
