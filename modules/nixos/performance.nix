# Performance tuning for a ThinkPad T480s:
#   - Intel 8th-gen U-series CPU (i5/i7) with UHD 620 graphics
#   - 16 GiB RAM
#   - 256 GB NVMe SSD
#
# This module is intentionally additive: it only adds new settings or tunes
# options that are not already defined elsewhere. It is imported by
# hosts/laptop/default.nix.
#
# WARNING: "mitigations=off" and disabling NVMe APST trade security/power for
# speed. Read the comments and remove them if you prefer the defaults.
{ config, lib, pkgs, ... }:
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
  # --------------------------------------------------------------- kernel ----
  boot.kernelParams = [
    # Disable the hardware watchdog (saves a little power/CPU).
    "nowatchdog"

    # Desktop responsiveness: full preemption (kernel >= 6.12).
    "preempt=full"

    # Transparent huge pages only where applications ask for them.
    "transparent_hugepage=madvise"

    # Intel GPU: framebuffer compression, panel self-refresh, faster boot,
    # and HuC firmware for hardware video decode.
    "i915.enable_fbc=1"
    "i915.enable_psr=1"
    "i915.fastboot=1"
    "i915.enable_guc=2"

    # NVMe: disable APST low-power states to avoid latency spikes/stutter.
    # This costs some idle power. Remove if battery life matters more.
    "nvme_core.default_ps_max_latency_us=0"

    # WARNING: disables Spectre/Meltdown/etc. CPU mitigations. This is a real
    # security trade-off; delete this line if the machine is not fully trusted.
    "mitigations=off"
  ];

  boot.kernelModules = [ "tcp_bbr" ];

  # The T480s codec can pop/crackle when the HDA controller is suspended.
  # This costs a little idle power but keeps audio clean.
  boot.extraModprobeConfig = "options snd_hda_intel power_save=0";

  boot.kernel.sysctl = {
    # zram-friendly virtual memory tuning (16 GiB RAM + compressed swap).
    "vm.swappiness" = 180;
    "vm.page-cluster" = 0;
    "vm.watermark_boost_factor" = 0;
    "vm.watermark_scale_factor" = 125;
    "vm.vfs_cache_pressure" = 50;

    # Flush dirty pages to the NVMe earlier to avoid write stalls.
    "vm.dirty_ratio" = 10;
    "vm.dirty_background_ratio" = 5;

    # Keep more file watches for editors/IDEs (Emacs, language servers).
    "fs.inotify.max_user_watches" = 524288;
    "fs.inotify.max_user_instances" = 1024;

    # Scheduler / network latency improvements.
    "kernel.sched_autogroup_enabled" = 1;
    "net.core.somaxconn" = 1024;
    "net.ipv4.tcp_fastopen" = 3;
    "net.core.default_qdisc" = "fq";
    "net.ipv4.tcp_congestion_control" = "bbr";
  };

  # -------------------------------------------------------------- memory ----
  # common.nix already enables zramSwap; tune it here.
  zramSwap = {
    memoryPercent = 50;
    algorithm = "zstd";
    priority = 100;
  };

  # Kill memory hogs in user slices before the whole desktop freezes.
  systemd.oomd.enableUserSlices = true;

  # ------------------------------------------------------------ CPU / GPU ----
  hardware.enableRedistributableFirmware = true;

  # Hardware video decode through the Intel media driver.
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
    VDPAU_DRIVER = "va_gl";
  };

  hardware.graphics.extraPackages = with pkgs; [
    intel-compute-runtime
    libvdpau-va-gl
    intel-gpu-tools
  ];

  # ---------------------------------------------------------- filesystem ----
  # Fewer writes on the NVMe.
  fileSystems."/".options = [ "noatime" ];

  # Keep the 256 GB disk from filling up with logs and NixOS docs.
  services.journald.settings.journal = {
    SystemMaxUse = "500M";
  };
  documentation.nixos.enable = false;

  # Garbage-collect old generations sooner than the 14-day default in
  # common.nix. This keeps a 256 GB disk from filling up.
  nix.gc.options = lib.mkForce "--delete-older-than 7d";

  # 16 GiB of RAM: keep parallel builds (Emacs, Godot, ...) from exhausting it.
  # The nix-community cache can provide some community/overlay builds.
  nix.settings = {
    max-jobs = 2;
    cores = 4;

    substituters = lib.mkAfter [ "https://nix-community.cachix.org" ];
    trusted-public-keys = lib.mkAfter [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  # ------------------------------------------------------------- services ----
  # Spread IRQs across CPU cores.
  services.irqbalance.enable = true;

  # Don't block boot waiting for a network connection.
  systemd.services.NetworkManager-wait-online.enable = false;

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

  # Better Wi-Fi throughput/latency (costs a little battery).
  networking.networkmanager.wifi.powersave = false;

  # Uncomment if the CPU is stuck at low clocks on AC power. The T480s is
  # usually fine with thermald (already enabled in common.nix).
  # services.throttled.enable = true;

  # ----------------------------------------------------------- monitoring ----
  environment.systemPackages = with pkgs; [
    lm_sensors # sensors
    nvtop # GPU/CPU monitor
    intel-gpu-tools # intel_gpu_top
    powertop # power analysis
    s-tui # terminal CPU stress/monitor
    stress-ng # CPU/memory stress tests
    fio # disk benchmarks
    smartmontools # smartctl
    nvme-cli # nvme smart-log/list
    iotop-c # per-process I/O
    sysstat # iostat, mpstat, sar
    ncdu # disk usage TUI
    duf # disk free
  ];
}
