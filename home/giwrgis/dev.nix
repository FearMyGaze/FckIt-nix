{ config, lib, pkgs, ... }:

let
  emacsPackage = pkgs.emacs-unstable-pgtk;
in
{
  # Emacs and development tools
  home.packages = with pkgs; [
    emacsPackage

    # Nix tooling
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
