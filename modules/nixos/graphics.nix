# Intel CPU + integrated GPU.
#
# Mesa (which hardware.graphics installs by default) provides the Intel ANV
# Vulkan driver. vulkan-loader/ vulkan-tools are added so Vulkan apps and
# `vulkaninfo` work; intel-media-driver provides hardware video decode (VA-API).
{ config, lib, pkgs, ... }:
{
  hardware.cpu.intel.updateMicrocode = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;

    extraPackages = with pkgs; [
      intel-media-driver
      libva-utils
      vulkan-loader
      vulkan-tools
    ];

    # 32-bit Vulkan loader for Wine / 32-bit games.
    extraPackages32 = with pkgs.pkgsi686Linux; [
      vulkan-loader
    ];
  };
}
