{ config, lib, pkgs, ... }:
let
  emacsPackage = pkgs.emacs-unstable-pgtk;
in
{
  # Emacs is built from the pinned emacs-overlay flake input (see flake.nix).
  #
  # Variants exposed by the overlay:
  #   emacs-unstable-pgtk  - release branch snapshot, pure GTK (default here)
  #   emacs-git-pgtk       - master / bleeding edge
  #   emacs-igc-pgtk       - master with the new IGC garbage collector
  #
  # You can also use nixpkgs' own `pkgs.emacs31-pgtk` if you ever want to drop
  # the overlay. Change only this line.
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

    # Native build tools commonly needed by Rust/Go/Godot projects
    gcc
    gnumake
    pkg-config
    gdb

    # Terminal file manager is installed/configured by programs.yazi below.
    # OpenCode is installed/configured by programs.opencode below.
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.uv.enable = true;

  programs.yazi = {
    enable = true;
    enableZshIntegration = true;

    # Tools used for previews, archives, PDFs, etc.
    extraPackages = with pkgs; [
      ffmpeg
      7zip
      poppler
      fd
      ripgrep
      fzf
      imagemagick
    ];
  };

  programs.opencode = {
    enable = true;
  };
}
