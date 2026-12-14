# Intel CPU + integrated GPU.
#
# Mesa (installed by hardware.graphics) provides the Intel ANV Vulkan driver.
# intel-media-driver provides hardware video decode through VA-API.
{ pkgs, ... }:
{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;

    extraPackages = with pkgs; [
      intel-media-driver
      libva-utils
      vulkan-loader
      vulkan-tools
      intel-compute-runtime
      libvdpau-va-gl
      intel-gpu-tools
    ];

    # 32-bit Vulkan loader for Wine / 32-bit games.
    extraPackages32 = with pkgs.pkgsi686Linux; [
      vulkan-loader
    ];
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
    VDPAU_DRIVER = "va_gl";
  };
}
