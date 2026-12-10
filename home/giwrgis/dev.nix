{ config, lib, pkgs, ... }:

{
  # Development tools and Doom Emacs
  home.packages = with pkgs; [
    zed-editor

    # Nix tooling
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
  ];

xdg.desktopEntries.btop = {
  name = "btop++";
  genericName = "System Monitor";
  comment = "System resource monitor";
  exec = "ghostty -e btop";
  terminal = false;
  type = "Application";
  icon = "btop";
  categories = [
    "System"
    "Monitor"
  ];
  settings = {
    Keywords = "system;process;task;";
  };
};

  home.sessionVariables = {
    ZED_ALLOW_ROOT = "true";
  };

  # Doom Emacs
  programs.doom-emacs = {
    enable = true;

    # Doom configuration directory
    doomDir = ./doom.d;
  };

  # Direnv
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # Python package manager
  programs.uv.enable = true;

  # Yazi
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
  };

  # OpenCode
  programs.opencode = {
    enable = true;
  };
}
