# =============================================================================
# TEMPLATE - REPLACE THIS FILE ON THE REAL MACHINE
# =============================================================================
#
# This file only exists so the flake evaluates. The disk labels below are
# placeholders and this configuration will NOT boot a real machine as-is.
#
# During the NixOS installation, generate the real file and copy it here:
#
#   sudo nixos-generate-config --root /mnt
#   sudo cp /mnt/etc/nixos/hardware-configuration.nix \
#     /path/to/FckIt-nix/hosts/laptop/hardware-configuration.nix
#
# Limine needs UEFI, so make sure /boot is a mounted EFI System Partition
# (vfat). Everything else (kernel modules, microcode, filesystem UUIDs) comes
# from the generated file.
# =============================================================================
{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ahci"
    "nvme"
    "usb_storage"
    "sd_mod"
    "rtsx_pci_sdmmc"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];

  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/BOOT";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [ ];

  networking.useDHCP = lib.mkDefault true;
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
