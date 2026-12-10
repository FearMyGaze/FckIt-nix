{ pkgs, ... }:
{
  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    # 64-bit Wine with a WoW64 prefix (runs both 32- and 64-bit Windows apps).
    wineWow64Packages.stable
    winetricks
    dxvk
    vulkan-tools
    bottles
  ];
}
