{ pkgs, inputs ... }:
{
  home.packages = with pkgs; [
    # Sway helpers / wayland utilities
    mako
    swaybg
    brightnessctl
    playerctl
    wl-clipboard
    sway-contrib.grimshot
    grim
    slurp
    swayimg

    # Desktop integration
    pavucontrol
    wiremix
    wireplumber
    alsa-utils
    networkmanagerapplet
    libnotify
    xdg-utils
    libreoffice

    # Browsers (Firefox itself is installed by modules/nixos/system.nix)
    google-chrome

    # Official ChatGPT desktop application
    chatgpt

    # Small CLI quality-of-life tools for the user
    btop
    tree
    ispell
    unzip
    zip
    file
    gh
    eza
    tldr
    yt-dlp
    nix-output-monitor

    # Development tools
    zed-editor
    nil
    nixd

    # Rust
    rustc
    cargo
    rustfmt
    clippy
    rust-analyzer

    # Go
    go
    gopls
    gotools
    delve

    # Python
    python3

    # Game development
    godot-mono
    dotnet-sdk

    # Native build tools
    gcc
    gnumake
    pkg-config
    gdb

    # Yazi preview and archive dependencies
    ffmpeg
    _7zz
    poppler
    fd
    ripgrep
    fzf
    imagemagick

    # Gaming
    # vulkan-tools is installed by modules/nixos/hardware/gpu-intel.nix
    wineWow64Packages.stable
    winetricks
    dxvk

    (inputs.claude-desktop.packages.${pkgs.system}.default.override {
         withCowork = false;
       }
    )
  ];
}
