{ config, lib, pkgs, ... }:
{
  wayland.windowManager.sway = {
    enable = true;

    # Sway itself comes from modules/nixos/desktop.nix
    package = null;

    xwayland = true;
    systemd.enable = true;

    config = {
      modifier = "Mod4";

      terminal = "${pkgs.ghostty}/bin/ghostty";
      menu = "${pkgs.fuzzel}/bin/fuzzel";

      fonts = {
        names = [
          "Maple Mono NF"
          "Noto Sans"
        ];
        size = 10.0;
      };

      # Waybar is launched through this bar block.
      bars = [
        {
          command = "${pkgs.waybar}/bin/waybar";
          statusCommand = null;
        }
      ];

      startup = [
        { command = "${pkgs.mako}/bin/mako"; }
        { command = "${pkgs.swaybg}/bin/swaybg -c '#1e1e2e'"; }
        { command = "${pkgs.blueman}/bin/blueman-applet"; }
        { command = "${pkgs.sway}/bin/swaymsg 'workspace number 1'"; }
        { command = "pcmanfm --daemon-mode"; }
      ];

      # Gaps configuration
      gaps = {
        inner = 8;
        outer = 4;
        smartGaps = true;
      };

      window = {
        border = 2;
        titlebar = false;
      };

      floating = {
        border = 2;
        titlebar = false;
      };

      # Catppuccin-inspired colors
      colors = {
        focused = {
          border = "#89b4fa";
          background = "#89b4fa";
          text = "#1e1e2e";
          indicator = "#f5e0dc";
          childBorder = "#89b4fa";
        };

        focusedInactive = {
          border = "#585b70";
          background = "#313244";
          text = "#cdd6f4";
          indicator = "#585b70";
          childBorder = "#585b70";
        };

        unfocused = {
          border = "#313244";
          background = "#1e1e2e";
          text = "#a6adc8";
          indicator = "#313244";
          childBorder = "#313244";
        };

        urgent = {
          border = "#f38ba8";
          background = "#f38ba8";
          text = "#1e1e2e";
          indicator = "#f38ba8";
          childBorder = "#f38ba8";
        };

        placeholder = {
          border = "#1e1e2e";
          background = "#1e1e2e";
          text = "#6c7086";
          indicator = "#1e1e2e";
          childBorder = "#1e1e2e";
        };
      };

      # Input configuration
      input = {
        "type:keyboard" = {
            xkb_layout = "us,gr";
        };

        "type:touchpad" = {
          tap = "enabled";
          natural_scroll = "enabled";
          dwt = "enabled";
          accel_profile = "adaptive";
        };
      };

      keybindings = {
        # Launchers
        "Mod4+Return" = "exec ${pkgs.ghostty}/bin/ghostty";
        "Mod4+d" = "exec ${pkgs.fuzzel}/bin/fuzzel";

        # Window management
        "Mod4+Shift+q" = "kill";
        "Mod4+Shift+r" = "reload";
        "Mod4+Shift+c" = "reload";
        "Mod4+Shift+x" = "exec swaywardlock -f";
        "Mod4+f" = "fullscreen toggle";
        "Mod4+Shift+space" = "floating toggle";
        "Mod4+space" = "input type:keyboard xkb_switch_layout next";
        "Mod4+a" = "focus parent";
        "Mod4+r" = "mode resize";
        "Mod4+minus" = "scratchpad show";
        "Mod4+Shift+minus" = "move scratchpad";
        "Mod4+Tab" = "workspace back_and_forth";

        "Mod4+Shift+e" =
          "exec ${pkgs.sway}/bin/swaynag -t warning -m 'Exit sway?' -b 'Yes' '${pkgs.sway}/bin/swaymsg exit'";

        # Focus
        "Mod4+Left" = "focus left";
        "Mod4+Down" = "focus down";
        "Mod4+Up" = "focus up";
        "Mod4+Right" = "focus right";

        "Mod4+h" = "focus left";
        "Mod4+j" = "focus down";
        "Mod4+k" = "focus up";
        "Mod4+l" = "focus right";

        # Move windows
        "Mod4+Shift+Left" = "move left";
        "Mod4+Shift+Down" = "move down";
        "Mod4+Shift+Up" = "move up";
        "Mod4+Shift+Right" = "move right";

        "Mod4+Shift+h" = "move left";
        "Mod4+Shift+j" = "move down";
        "Mod4+Shift+k" = "move up";
        "Mod4+Shift+l" = "move right";

        # Workspaces
        "Mod4+1" = "workspace number 1";
        "Mod4+2" = "workspace number 2";
        "Mod4+3" = "workspace number 3";
        "Mod4+4" = "workspace number 4";
        "Mod4+5" = "workspace number 5";
        "Mod4+6" = "workspace number 6";
        "Mod4+7" = "workspace number 7";
        "Mod4+8" = "workspace number 8";
        "Mod4+9" = "workspace number 9";
        "Mod4+0" = "workspace number 10";

        # Move containers to workspaces
        "Mod4+Shift+1" = "move container to workspace number 1";
        "Mod4+Shift+2" = "move container to workspace number 2";
        "Mod4+Shift+3" = "move container to workspace number 3";
        "Mod4+Shift+4" = "move container to workspace number 4";
        "Mod4+Shift+5" = "move container to workspace number 5";
        "Mod4+Shift+6" = "move container to workspace number 6";
        "Mod4+Shift+7" = "move container to workspace number 7";
        "Mod4+Shift+8" = "move container to workspace number 8";
        "Mod4+Shift+9" = "move container to workspace number 9";
        "Mod4+Shift+0" = "move container to workspace number 10";

        # Media and hardware keys
        "XF86AudioRaiseVolume" =
          "exec ${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+";

        "XF86AudioLowerVolume" =
          "exec ${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";

        "XF86AudioMute" =
          "exec ${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";

        "XF86AudioMicMute" =
          "exec ${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";

        "XF86AudioPlay" =
          "exec ${pkgs.playerctl}/bin/playerctl play-pause";

        "XF86AudioNext" =
          "exec ${pkgs.playerctl}/bin/playerctl next";

        "XF86AudioPrev" =
          "exec ${pkgs.playerctl}/bin/playerctl previous";

        "XF86MonBrightnessUp" =
          "exec ${pkgs.brightnessctl}/bin/brightnessctl set 5%+";

        "XF86MonBrightnessDown" =
          "exec ${pkgs.brightnessctl}/bin/brightnessctl set 5%-";

        # Screenshot region into clipboard
        "Print" =
          "exec ${pkgs.grim}/bin/grim -g \"$(${pkgs.slurp}/bin/slurp)\" - | ${pkgs.wl-clipboard}/bin/wl-copy";
      };
    };
  };
}
