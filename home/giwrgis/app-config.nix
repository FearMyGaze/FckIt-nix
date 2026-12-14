{ config, inputs, pkgs, ... }:
let
  swaywardlock = inputs.swaywardlock.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  # ------------------------------------------------------ terminal / menu ----
  programs.ghostty = {
    enable = true;

    settings = {
      font-family = "Maple Mono NF";
      font-size = 11;
      theme = "catppuccin-mocha";
      background-opacity = 0.95;
      window-padding-x = 8;
      window-padding-y = 8;
      mouse-hide-while-typing = true;
    };

    # Custom theme written to $XDG_CONFIG_HOME/ghostty/themes/catppuccin-mocha.
    themes."catppuccin-mocha" = {
      background = "1e1e2e";
      foreground = "cdd6f4";
      cursor-color = "f5e0dc";
      cursor-text = "1e1e2e";
      selection-background = "585b70";
      selection-foreground = "cdd6f4";
      palette = [
        "0=#45475a"
        "1=#f38ba8"
        "2=#a6e3a1"
        "3=#f9e2af"
        "4=#89b4fa"
        "5=#f5c2e7"
        "6=#94e2d5"
        "7=#bac2de"
        "8=#585b70"
        "9=#f38ba8"
        "10=#a6e3a1"
        "11=#f9e2af"
        "12=#89b4fa"
        "13=#f5c2e7"
        "14=#94e2d5"
        "15=#a6adc8"
      ];
    };
  };

  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        font = "Maple Mono NF:size=12";
        prompt = "> ";
        width = 30;
        lines = 12;
        terminal = "ghostty";
      };
      colors = {
        background = "1e1e2eff";
        text = "cdd6f4ff";
        selection = "89b4faff";
        selection-text = "1e1e2eff";
      };
    };
  };

  # ---------------------------------------------------------------- shell ----
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    # Keep the legacy dotDir (home directory) and silence the stateVersion
    # 25.11 default-change warning.
    dotDir = config.home.homeDirectory;

    history = {
      size = 10000;
      save = 10000;
    };

    shellAliases = {
      ll = "eza -lah --group-directories-first --git";
      la = "eza -A --group-directories-first";
      rebuild = "sudo nixos-rebuild switch --flake .#laptop";
      update = "nix flake update && sudo nixos-rebuild switch --flake .#laptop";
    };

    # Printed every time an interactive shell starts.
    initContent = ''
      printf '\033[1;31m%s\033[0m\n' 'Be carefull'
      printf '%s\n' 'This machine has no brain use your own'
    '';
  };

  # Shell-integrated CLI tools.
  programs.bat.enable = true;

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.lazygit = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.fastfetch.enable = true;

  programs.yazi = {
    enable = true;
    enableZshIntegration = true;

    # Keep the legacy wrapper name and silence the stateVersion 25.11
    # default-change warning.
    shellWrapperName = "yy";
  };

  # ------------------------------------------------------------------ git ----
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "Giorgos Papoulias";
        email = "21319033+FearMyGaze@users.noreply.github.com";
      };

      credential = {
        helper = "!gh auth git-credential";
      };
    };
  };

  # ------------------------------------------------------- session services ----
  services.swayidle = {
    enable = true;
    systemdTargets = [ "sway-session.target" ];

    events = {
      "before-sleep" = "${swaywardlock}/bin/swaywardlock -f";
      lock = "swaymsg input type:keyboard xkb_switch_layout 0 && ${swaywardlock}/bin/swaywardlock -f";
    };

    timeouts = [
      {
        timeout = 300;
        command = "${swaywardlock}/bin/swaywardlock -f";
      }
      {
        timeout = 600;
        command = "${pkgs.sway}/bin/swaymsg 'output * dpms off'";
        resumeCommand = "${pkgs.sway}/bin/swaymsg 'output * dpms on'";
      }
    ];
  };

  services.udiskie = {
    enable = true;
    automount = true;
    notify = true;
    tray = "never";
  };

  # ---------------------------------------------------------------- theme ----
  home.pointerCursor = {
    enable = true;
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 24;
    gtk.enable = true;
    sway.enable = true;
  };

  gtk = {
    enable = true;

    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };

    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };

    # Keep GTK4 applications on the same theme. This preserves the legacy
    # behaviour and silences the stateVersion 25.11 default-change warning.
    gtk4.theme = config.gtk.theme;
  };

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
  };

  # --------------------------------------------------- default applications ----
  xdg = {
    enable = true;

    # Firefox is the default browser. Chrome is installed but only used when
    # explicitly selected (or via its own menu entry / `google-chrome`).
    mimeApps = {
      enable = true;
      defaultApplications = {
        "application/xhtml+xml" = "firefox.desktop";
        "text/html" = "firefox.desktop";
        "x-scheme-handler/http" = "firefox.desktop";
        "x-scheme-handler/https" = "firefox.desktop";
        "x-scheme-handler/about" = "firefox.desktop";
        "x-scheme-handler/unknown" = "firefox.desktop";
      };
    };
  };
}
