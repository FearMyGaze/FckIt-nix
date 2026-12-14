# Power management and the AC/battery power-profile switch.
{ pkgs, ... }:
let
  # Choose the power profile from the AC state. Runs at boot and whenever the
  # mains adapter is plugged in or unplugged (see the udev rule below).
  powerProfileAuto = pkgs.writeShellScript "power-profile-auto" ''
    set -eu

    online=0
    for type in /sys/class/power_supply/*/type; do
      [ -r "$type" ] || continue
      [ "$(cat "$type")" = "Mains" ] || continue
      if [ "$(cat "$(dirname "$type")/online")" = "1" ]; then
        online=1
      fi
    done

    if [ "$online" = "1" ]; then
      ${pkgs.power-profiles-daemon}/bin/powerprofilesctl set performance || true
    else
      ${pkgs.power-profiles-daemon}/bin/powerprofilesctl set balanced || true
    fi
  '';
in
{
  services.upower.enable = true;
  services.thermald.enable = true;
  services.power-profiles-daemon.enable = true;

  # Allow the brightness keys to work without root access to the backlight.
  services.udev.packages = with pkgs; [
    brightnessctl
  ];

  # Performance on AC, balanced on battery.
  systemd.services.power-profile-auto = {
    description = "Set the power profile from the AC/battery state";
    wantedBy = [ "multi-user.target" ];
    wants = [ "power-profiles-daemon.service" ];
    after = [ "power-profiles-daemon.service" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = powerProfileAuto;
    };
  };

  # Re-run the profile selection when the charger is plugged/unplugged.
  services.udev.extraRules = ''
    SUBSYSTEM=="power_supply", ATTR{type}=="Mains", ACTION=="change", RUN+="${pkgs.systemd}/bin/systemctl --no-block restart power-profile-auto.service"
  '';
}
