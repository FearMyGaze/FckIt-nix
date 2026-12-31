# System-wide configuration for the laptop.
#
# Everything that is not boot-loader, Intel GPU, or power-management specific
# lives here, grouped in reading order:
#
#   locale & time -> hardware support -> audio -> fonts -> users & security
#   -> packages -> Nix -> networking -> desktop -> session & lock
#   -> kernel tuning -> memory & swap -> storage -> services -> logging
#   -> session environment
#
# Boot loader and kernel command-line defaults live in boot.nix; Intel GPU and
# power management live in hardware/gpu-intel.nix and hardware/power.nix.
{ config, inputs, lib, pkgs, ... }:
{
  # --------------------------------------------------------- locale & time ----
  time.timeZone = "Europe/Athens";

  i18n = {
    defaultLocale = "en_US.UTF-8";

    supportedLocales = [
      "en_US.UTF-8/UTF-8"
      "el_GR.UTF-8/UTF-8"
    ];

    extraLocaleSettings = {
      LC_ADDRESS = "el_GR.UTF-8";
      LC_IDENTIFICATION = "el_GR.UTF-8";
      LC_MEASUREMENT = "el_GR.UTF-8";
      LC_MONETARY = "el_GR.UTF-8";
      LC_NAME = "el_GR.UTF-8";
      LC_NUMERIC = "el_GR.UTF-8";
      LC_PAPER = "el_GR.UTF-8";
      LC_TELEPHONE = "el_GR.UTF-8";
      LC_TIME = "el_GR.UTF-8";
    };
  };

  console.keyMap = "us";

  # ------------------------------------------------------ hardware support ----
  # CPU microcode, firmware updates, and Bluetooth.
  hardware.cpu.intel.updateMicrocode = true;
  hardware.enableRedistributableFirmware = true;
  services.fwupd.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };
  services.blueman.enable = true;

  # ---------------------------------------------------------------- audio ----
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Realtime scheduling for PipeWire (audio without xruns).
  security.rtkit.enable = true;

  # The T480s codec can pop/crackle when the HDA controller is suspended.
  # This costs a little idle power but keeps audio clean.
  boot.extraModprobeConfig = "options snd_hda_intel power_save=0";

  # ---------------------------------------------------------------- fonts ----
  # Maple Mono NF is the primary font everywhere. Noto/DejaVu/Liberation are
  # kept only as fallbacks for glyphs Maple Mono does not ship (Greek, emoji,
  # CJK, etc.), since it covers Latin and the standard accent set.
  fonts.packages = with pkgs; [
    maple-mono.NF
    noto-fonts
    noto-fonts-color-emoji
    dejavu_fonts
    liberation_ttf
  ];

  fonts.fontconfig.defaultFonts = {
    monospace = [ "Maple Mono NF" ];
    sansSerif = [
      "Maple Mono NF"
      "Noto Sans"
    ];
    serif = [
      "Maple Mono NF"
      "Noto Serif"
    ];
  };

  # ---------------------------------------------------- users & security ----
  programs.zsh.enable = true;

  users.users.giwrgis = {
    isNormalUser = true;
    description = "Giwrgis";
    home = "/home/giwrgis";
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
      "input"
    ];
    # Change this immediately after the first login with `passwd`.
    initialPassword = "changeme";
  };

  security.sudo.wheelNeedsPassword = true;
  security.polkit.enable = true;

  # ------------------------------------------------------------- packages ----
  environment.systemPackages = with pkgs; [
    # Session locker built by the flake input (see session & lock below).
    inputs.swaywardlock.packages.${pkgs.stdenv.hostPlatform.system}.default

    # basic CLI
    git
    curl
    wget
    nano
    btop
    tree
    unzip
    zip
    file
    lsof
    jq
    ripgrep
    fd

    # hardware / disks
    pciutils
    usbutils
    parted
    gptfdisk
    ntfs3g

    # Android phone auto mounting
    glib
    gvfs
    libmtp
    pcmanfm

    # wayland clipboard tools (also useful outside Sway)
    wl-clipboard

    # monitoring and diagnostics
    lm_sensors
    nvtop
    intel-gpu-tools
    powertop
    s-tui
    stress-ng
    fio
    smartmontools
    nvme-cli
    iotop-c
    sysstat
    ncdu
    duf
  ];

  # ------------------------------------------------------------------ nix ----
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [
        "root"
        "@wheel"
      ];
      auto-optimise-store = true;

      # 16 GiB of RAM: keep parallel builds (Emacs, Godot, ...) from exhausting
      # it. The nix-community cache can provide some community/overlay builds.
      max-jobs = 2;
      cores = 4;

      substituters = lib.mkAfter [ "https://nix-community.cachix.org"
            "https://danielbodart.cachix.org"];

      trusted-public-keys = lib.mkAfter [
              "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
              "danielbodart.cachix.org-1:751qv4GxLFJCThWMEw1WL6kUqY0DpF6oqPqsLKnnEwU="
        ];
    };

    gc = {
      automatic = true;
      dates = "weekly";
      # Keep a 256 GB disk from filling up with old generations.
      options = "--delete-older-than 7d";
    };

    optimise.automatic = true;
  };

  # ------------------------------------------------------------ networking ----
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;

  # Tailscale mesh VPN. After the first boot, run `sudo tailscale up`.
  services.tailscale = {
    enable = true;
    openFirewall = true;
  };

  # Don't block boot waiting for a network connection.
  systemd.services.NetworkManager-wait-online.enable = false;

  # Better Wi-Fi throughput/latency (costs a little battery).
  networking.networkmanager.wifi.powersave = false;

  # --------------------------------------------------------------- desktop ----
  # Sway is installed system-wide (wrapped with the right environment).
  # The actual configuration is generated by Home Manager in
  # home/giwrgis/sway.nix.
  programs.sway = {
    enable = true;
    xwayland.enable = true;
  };

  # Firefox is installed system-wide so it is always available as the default
  # browser (see home/giwrgis/app-config.nix for the MIME associations).
  programs.firefox.enable = true;

  # Portals used by Sway for screenshots, screen sharing, file pickers, etc.
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-wlr
    ];
  };

  # Minimal text-mode login manager. It authenticates with PAM and starts Sway.
  services.greetd = {
    enable = true;
    useTextGreeter = true;

    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-user-session --cmd ${config.programs.sway.package}/bin/sway";
      user = "greeter";
    };
  };

  # -------------------------------------------------------- session & lock ----
  # Allow the lock screens to authenticate against PAM.
  security.pam.services.swaylock = { };
  security.pam.services.swaywardlock = { };

  # Gamemode is system-level; the Wine/DXVK packages live in Home Manager.
  programs.gamemode.enable = true;

  # -------------------------------------------------------- kernel tuning ----
  # Tuned for a ThinkPad T480s:
  #   - Intel 8th-gen U-series CPU (i5/i7) with UHD 620 graphics
  #   - 16 GiB RAM
  #   - 256 GB NVMe SSD
  #
  # WARNING: "mitigations=off" and disabling NVMe APST trade security/power for
  # speed. Read the comments and remove them if you prefer the defaults.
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

  # Spread IRQs across CPU cores.
  services.irqbalance.enable = true;

  # Uncomment if the CPU is stuck at low clocks on AC power. The T480s is
  # usually fine with thermald (already enabled in hardware/power.nix).
  # services.throttled.enable = true;

  # ------------------------------------------------------- memory & swap ----
  # Compressed RAM swap is the first tier: it is much faster than the NVMe
  # swapfile and avoids most of the writes to disk.
  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "zstd";
    priority = 100;
  };

  # Kill memory hogs in user slices before the whole desktop freezes.
  systemd.oomd.enableUserSlices = true;

  # Hibernation (suspend-to-disk) using an 8 GiB swapfile.
  #
  # nixos-unstable always uses systemd in the initrd and this machine boots via
  # UEFI (Limine). Before hibernating, systemd records the swapfile's device and
  # physical offset in the EFI variable `HibernateLocation`; on the next boot
  # `systemd-hibernate-resume` reads that variable and restores the image. No
  # `resume_offset=` kernel parameter is needed.
  #
  # The hibernation image must fit in the swapfile. With 16 GiB of RAM, 8 GiB is
  # only enough when roughly 8 GiB or less is in use. If `systemctl hibernate`
  # reports that there is not enough swap space, raise `size` to 16384.
  swapDevices = [
    {
      device = "/swapfile";
      size = 8192; # MiB
      # zram has priority 100, so it is used for normal swapping first; the
      # swapfile is the fallback and the hibernation target.
      priority = 10;
    }
  ];

  # Deliberately do NOT set boot.resumeDevice. NixOS would add `resume=` to the
  # kernel command line, and systemd prefers that (with offset 0) over the EFI
  # `HibernateLocation` variable, which would break resume from a swapfile.

  # -------------------------------------------------------------- storage ----
  services.udisks2.enable = true;
  services.gvfs.enable = true;
  services.gnome.gnome-keyring.enable = true;
  services.fstrim.enable = true;

  # Fewer writes on the NVMe.
  fileSystems."/".options = [ "noatime" ];

  # ------------------------------------------------------------- services ----
  programs.dconf.enable = true;
  programs.nix-ld.enable = true;
  programs.localsend.enable = true;

  # CUPS printing. If a printer is not detected automatically, add a driver
  # package to services.printing.drivers and rebuild.
  services.printing.enable = true;

  # mDNS/DNS-SD discovery for printers and other devices. Wired printers work
  # without it, but this makes network printers and future devices discoverable.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # -------------------------------------------------------------- logging ----
  # Keep the 256 GB disk from filling up with logs and NixOS docs.
  services.journald.settings.Journal = {
    SystemMaxUse = "500M";
  };

  documentation.nixos.enable = false;

  # ------------------------------------------------------------ environment ----
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
  };
}
