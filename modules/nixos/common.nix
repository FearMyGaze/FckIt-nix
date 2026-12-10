{
  config,
  lib,
  pkgs,
  ...
}:
{
  # ---------------------------------------------------------------- boot ----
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

  # ---------------------------------------------------------- networking ----
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;

  # Tailscale mesh VPN. After the first boot, run `sudo tailscale up`.
  services.tailscale = {
    enable = true;
    openFirewall = true;
  };

  # -------------------------------------------------------------- locale ----

  # -------------------------------------------------------------- locale ----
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

  # ----------------------------------------------------------------- nix ----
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
    };

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };

    optimise.automatic = true;
  };

  # --------------------------------------------------------------- audio ----
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true;

  # ----------------------------------------------------------- bluetooth ----
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };
  services.blueman.enable = true;

  # ---------------------------------------------------------- power/ disks --
  services.upower.enable = true;
  services.thermald.enable = true;
  services.fwupd.enable = true;
  services.power-profiles-daemon.enable = true;
  services.fstrim.enable = true;
  zramSwap.enable = true;

  services.udisks2.enable = true;
  services.gvfs.enable = true;
  services.gnome.gnome-keyring.enable = true;

  # -------------------------------------------------------- desktop plumbing --
  programs.dconf.enable = true;
  programs.nix-ld.enable = true;
  programs.localsend.enable = true;
  security.polkit.enable = true;
  security.sudo.wheelNeedsPassword = true;

  # --------------------------------------------------------------- users ----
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

  # --------------------------------------------------------------- fonts ----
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

  # ---------------------------------------------------------- environment ----
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
  };

  environment.systemPackages = with pkgs; [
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
  ];
}
