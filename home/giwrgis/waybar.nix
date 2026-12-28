{ config, lib, pkgs, ... }:
let
  # Absolute path, so waybar does not depend on the session PATH including the
  # Home Manager profile.
  themeToggle = builtins.head (
    builtins.filter (p: p.name == "theme-toggle") config.home.packages
  );
in
{
  programs.waybar = {
    enable = true;

    settings = [
      {
        layer = "top";
        position = "top";
        height = 32;
        spacing = 4;

        modules-left = [
          "sway/workspaces"
          "sway/mode"
          "sway/window"
        ];
        modules-center = [ "clock" ];
        modules-right = [
          "pulseaudio"
          "bluetooth"
          "network"
          "cpu"
          "memory"
          "battery"
          "sway/language"
          "tray"
          "custom/theme"
          "custom/power"
        ];

        "sway/workspaces" = {
          disable-scroll = true;
          all-outputs = true;
          format = "{name}";
        };

        "sway/mode" = {
          format = "{}";
        };

        "sway/window" = {
          max-length = 60;
        };

        clock = {
          format = "󰥔 {:%a %d %b  %H:%M}";
          tooltip-format = "{:%Y-%m-%d}";
        };

        cpu = {
          format = "󰻠 {usage}%";
        };

        memory = {
          format = "󰍛 {used:0.1f}G";
        };

        battery = {
          states = {
            warning = 30;
            critical = 15;
          };
          format = "{icon} {capacity}%";
          format-charging = "󰂄 {capacity}%";
          format-plugged = "󰚥 {capacity}%";
          format-icons = [
            "󰁺"
            "󰁻"
            "󰁼"
            "󰁽"
            "󰁾"
            "󰁿"
            "󰂀"
            "󰂁"
            "󰂂"
            "󰁹"
          ];
        };

        network = {
          format-wifi = "󰤨 {essid}";
          format-ethernet = "󰈀 {ifname}";
          format-disconnected = "󰖪 offline";
          tooltip-format = "{ifname} via {gwaddr}";
          on-click = "nm-connection-editor";
        };

        pulseaudio = {
          format = "{icon} {volume}%";
          format-muted = "󰖁 muted";
          format-icons = {
            default = [
              "󰕿"
              "󰖀"
              "󰕾"
            ];
          };
          on-click = "pavucontrol";
        };

        bluetooth = {
          format = "󰂯";
          format-connected = "󰂱 {device_alias}";
          format-disabled = "󰂲";
          tooltip-format = "{controller_alias}\t{controller_address}";
          on-click = "blueman-manager";
        };

        tray = {
          spacing = 10;
        };

        "sway/language" = {
          format = "⌨ {short}";
          format-en = "EN";
          format-el = "GR";
          tooltip = true;
          tooltip-format = "Keyboard: {long}";
        };

        "custom/theme" = {
          # Shows the current mode (moon/sun) and toggles light/dark on click.
          # `theme-toggle` lives in home/giwrgis/theming.nix.
          exec = "${themeToggle}/bin/theme-toggle status";
          interval = "once";
          signal = 8;
          tooltip = false;
          on-click = "${themeToggle}/bin/theme-toggle";
        };

        "custom/power" = {
          format = "⏻";
          tooltip = false;
          on-click = "systemctl poweroff";
        };
      }
    ];

    style = ''
      @import url("file://${config.home.homeDirectory}/.config/waybar/theme.css");

      * {
        font-family: "Maple Mono NF", "Noto Sans", sans-serif;
        font-size: 13px;
        min-height: 0;
      }

      window#waybar {
        background: alpha(@bar_bg, 0.95);
        color: @bar_fg;
      }

      #workspaces button {
        padding: 0 8px;
        color: @inactive;
        background: transparent;
        border-radius: 6px;
      }

      #workspaces button.focused,
      #workspaces button.active {
        color: @accent_fg;
        background: @accent;
      }

      #workspaces button.urgent {
        color: @accent_fg;
        background: @urgent;
      }

      #clock,
      #cpu,
      #memory,
      #battery,
      #network,
      #pulseaudio,
      #bluetooth,
      #tray,
      #mode,
      #language,
      #custom-theme,
      #custom-power {
        padding: 0 10px;
        margin: 4px 2px;
        border-radius: 6px;
        background: @module_bg;
      }

      #custom-theme {
        color: @theme;
      }

      #custom-power {
        color: @urgent;
      }

      #battery.warning {
        color: @warning;
      }

      #battery.critical {
        color: @urgent;
      }

      #network.disconnected {
        color: @urgent;
      }

      #pulseaudio.muted {
        color: @muted;
      }
    '';
  };
}
