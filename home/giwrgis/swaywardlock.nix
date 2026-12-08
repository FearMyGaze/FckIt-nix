{ config, lib, pkgs, ... }:

{
  xdg.configFile."swaywardlock/config.kdl".text = ''
    general {
        hide-cursor
    }

    auth {
        pam service="swaywardlock"
    }

    background {
        color "#E8E8E3"
    }

    // Top-left workstation identification
    label {
        text "GIWRGIS / WORKSTATION"
        font "Maple Mono NF 13"
        color "#66866F"
        align "left"
        halign "left"
        valign "top"
        position 64 -105
    }

    // Industrial green divider
    shape {
        size 520 3
        color "#66866F"
        halign "left"
        valign "top"
        position 64 -72
    }

    // Main clock
    label {
        text "$TIME"
        font "Maple Mono NF 76"
        color "#303632"
        align "center"
        halign "center"
        valign "center"
        position 0 110
    }

    // Authentication information
    label {
        text "SECURE SESSION / AUTHENTICATION REQUIRED"
        font "Noto Sans 13"
        color "#424A46"
        align "center"
        halign "center"
        valign "center"
        position 0 35
    }

    // Password input
    input-field {
        size 440 68
        corner-radius 10
        inner-color "#F5F5F0"
        outline {
            width 2
            color "#66866F"
        }
        font "Noto Sans 16"
        font-color "#303632"
        placeholder-text "Enter your password"
        dots size=0.25 spacing=0.2 center=true corner-radius=-1
        fade-on-empty false
        position 0 -70
    }
  '';
}
