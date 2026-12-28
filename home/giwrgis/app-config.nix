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
      # Ghostty switches automatically with the desktop colour scheme.
      theme = "light:Gruvbox Light,dark:Gruvbox Dark";
      background-opacity = 0.95;
      window-padding-x = 8;
      window-padding-y = 8;
      mouse-hide-while-typing = true;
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
        # Colours are written by `theme-toggle` (see theming.nix).
        include = "~/.config/fuzzel/theme.ini";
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
