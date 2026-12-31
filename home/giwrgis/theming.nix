# App theming: Gruvbox light/dark, GTK, Qt, icons and cursor.
#
# Both variants are installed and switching happens at runtime. The
# `theme-toggle` command (bound to the waybar button) updates GTK/Qt apps, the
# icon theme, waybar, fuzzel and the Sway borders/background immediately -- no
# rebuild needed. The choice is stored in `$XDG_STATE_HOME/theme-mode`.
#
# Ghostty follows the desktop colour scheme automatically and reads
# "light:Gruvbox Light,dark:Gruvbox Dark" from app-config.nix.
#
# Changing the theme names or customising the palettes below still requires a
# rebuild. `theme-toggle light|dark` also works from a terminal.
{ lib, pkgs, ... }:
let
  themes = {
    dark = {
      name = "dark";
      gtk = "Gruvbox-Dark";
      icons = "Gruvbox-Plus-Dark";
      colorScheme = "prefer-dark";
      palette = {
        bg = "#282828";
        bgAlt = "#3c3836";
        bgAlt2 = "#504945";
        fg = "#ebdbb2";
        fgDim = "#928374";
        accent = "#fabd2f";
        accentFg = "#282828";
        red = "#fb4934";
        yellow = "#fabd2f";
        blue = "#83a598";
        green = "#b8bb26";
        aqua = "#8ec07c";
        orange = "#fe8019";
      };
    };

    light = {
      name = "light";
      gtk = "Gruvbox-Light";
      icons = "Gruvbox-Plus-Light";
      colorScheme = "default";
      palette = {
        bg = "#fbf1c7";
        bgAlt = "#ebdbb2";
        bgAlt2 = "#d5c4a1";
        fg = "#3c3836";
        fgDim = "#928374";
        accent = "#b57614";
        accentFg = "#fbf1c7";
        red = "#9d0006";
        yellow = "#b57614";
        blue = "#076678";
        green = "#79740e";
        aqua = "#427b58";
        orange = "#af3a03";
      };
    };
  };

  # The mode a new session starts in. `theme-toggle` changes it at runtime.
  defaultMode = "dark";

  # Waybar imports this file at runtime; only the colours live here so the rest
  # of the CSS stays in waybar.nix.
  waybarTheme =
    t:
    pkgs.writeText "waybar-gruvbox-${t.name}.css" ''
      @define-color bar_bg ${t.palette.bg};
      @define-color bar_fg ${t.palette.fg};
      @define-color module_bg ${t.palette.bgAlt};
      @define-color accent ${t.palette.accent};
      @define-color accent_fg ${t.palette.accentFg};
      @define-color inactive ${t.palette.fgDim};
      @define-color urgent ${t.palette.red};
      @define-color warning ${t.palette.yellow};
      @define-color muted ${t.palette.fgDim};
      @define-color theme ${t.palette.aqua};
    '';

  # fuzzel reads this through `include=` on every launch, so it also updates
  # without a rebuild (new launcher invocations use the new colours).
  fuzzelColor = c: "${builtins.substring 1 6 c}ff";
  fuzzelTheme =
    t:
    let
      p = t.palette;
    in
    pkgs.writeText "fuzzel-gruvbox-${t.name}.ini" ''
      [main]
      icon-theme=${t.icons}

      [colors]
      background=${fuzzelColor p.bg}
      text=${fuzzelColor p.fg}
      message=${fuzzelColor p.fg}
      prompt=${fuzzelColor p.blue}
      placeholder=${fuzzelColor p.fgDim}
      input=${fuzzelColor p.fg}
      match=${fuzzelColor p.accent}
      selection=${fuzzelColor p.bgAlt}
      selection-text=${fuzzelColor p.fg}
      selection-match=${fuzzelColor p.accent}
      counter=${fuzzelColor p.fgDim}
      border=${fuzzelColor p.bgAlt2}
    '';

  themeToggle = pkgs.writeShellScriptBin "theme-toggle" ''
    set -eu

    state_dir="''${XDG_STATE_HOME:-$HOME/.local/state}"
    config_dir="''${XDG_CONFIG_HOME:-$HOME/.config}"
    state_file="$state_dir/theme-mode"

    current="${defaultMode}"
    if [ -r "$state_file" ]; then
      current="$(cat "$state_file")"
    fi

    case "''${1:-toggle}" in
      status)
        if [ "$current" = "dark" ]; then
          printf '%s\n' "󰖔"
        else
          printf '%s\n' "󰖨"
        fi
        exit 0
        ;;
      light | dark)
        next="$1"
        ;;
      apply)
        next="$current"
        ;;
      *)
        if [ "$current" = "dark" ]; then
          next=light
        else
          next=dark
        fi
        ;;
    esac

    if [ "$next" = "dark" ]; then
      gtk_theme="${themes.dark.gtk}"
      icon_theme="${themes.dark.icons}"
      color_scheme="${themes.dark.colorScheme}"
      waybar_theme=${waybarTheme themes.dark}
      fuzzel_theme=${fuzzelTheme themes.dark}
      accent="${themes.dark.palette.accent}"
      accent_fg="${themes.dark.palette.accentFg}"
      bg="${themes.dark.palette.bg}"
      bg_alt="${themes.dark.palette.bgAlt}"
      bg_alt2="${themes.dark.palette.bgAlt2}"
      fg="${themes.dark.palette.fg}"
      fg_dim="${themes.dark.palette.fgDim}"
      urgent="${themes.dark.palette.red}"
      indicator="${themes.dark.palette.orange}"
    else
      gtk_theme="${themes.light.gtk}"
      icon_theme="${themes.light.icons}"
      color_scheme="${themes.light.colorScheme}"
      waybar_theme=${waybarTheme themes.light}
      fuzzel_theme=${fuzzelTheme themes.light}
      accent="${themes.light.palette.accent}"
      accent_fg="${themes.light.palette.accentFg}"
      bg="${themes.light.palette.bg}"
      bg_alt="${themes.light.palette.bgAlt}"
      bg_alt2="${themes.light.palette.bgAlt2}"
      fg="${themes.light.palette.fg}"
      fg_dim="${themes.light.palette.fgDim}"
      urgent="${themes.light.palette.red}"
      indicator="${themes.light.palette.orange}"
    fi

    mkdir -p "$state_dir" "$config_dir/waybar" "$config_dir/fuzzel"
    printf '%s\n' "$next" > "$state_file"

    # The Nix store copies are read-only. Remove the old files and install the
    # new ones writable so later toggles can replace them again.
    ${pkgs.coreutils}/bin/rm -f -- \
      "$config_dir/waybar/theme.css" \
      "$config_dir/fuzzel/theme.ini"
    ${pkgs.coreutils}/bin/install -m 0644 "$waybar_theme" "$config_dir/waybar/theme.css"
    ${pkgs.coreutils}/bin/install -m 0644 "$fuzzel_theme" "$config_dir/fuzzel/theme.ini"

    # Keep going if the session bus/dconf is not available for some reason.
    ${pkgs.glib}/bin/gsettings set org.gnome.desktop.interface gtk-theme "$gtk_theme" ||
      echo "theme-toggle: failed to set GTK theme" >&2
    ${pkgs.glib}/bin/gsettings set org.gnome.desktop.interface color-scheme "$color_scheme" ||
      echo "theme-toggle: failed to set colour scheme" >&2
    ${pkgs.glib}/bin/gsettings set org.gnome.desktop.interface icon-theme "$icon_theme" ||
      echo "theme-toggle: failed to set icon theme" >&2

    # Refresh the waybar indicator and re-read its stylesheet.
    ${pkgs.procps}/bin/pkill -SIGRTMIN+8 -x waybar 2>/dev/null || true
    ${pkgs.procps}/bin/pkill -SIGUSR2 -x waybar 2>/dev/null || true

    # Sway borders and background, when running inside a session.
    if [ -n "''${SWAYSOCK:-}" ] && [ -x ${pkgs.sway}/bin/swaymsg ]; then
      swaymsg=${pkgs.sway}/bin/swaymsg
      $swaymsg client.focused "$accent" "$accent" "$accent_fg" "$indicator" "$accent" >/dev/null 2>&1 || true
      $swaymsg client.focused_inactive "$bg_alt2" "$bg_alt" "$fg" "$bg_alt2" "$bg_alt2" >/dev/null 2>&1 || true
      $swaymsg client.unfocused "$bg" "$bg" "$fg_dim" "$bg" "$bg" >/dev/null 2>&1 || true
      $swaymsg client.urgent "$urgent" "$urgent" "$accent_fg" "$urgent" "$urgent" >/dev/null 2>&1 || true
      $swaymsg client.placeholder "$bg" "$bg" "$fg_dim" "$bg" "$bg" >/dev/null 2>&1 || true
      $swaymsg "output * bg $bg solid_color" >/dev/null 2>&1 || true
    fi
  '';
in
{
  home.packages = [
    themeToggle
  ];

  # Create the runtime theme files before the first session so waybar and
  # fuzzel have something to read even before `theme-toggle apply` runs.
  home.activation.themeFiles = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    config_dir="''${XDG_CONFIG_HOME:-$HOME/.config}"
    mkdir -p "$config_dir/waybar" "$config_dir/fuzzel"

    if [ ! -e "$config_dir/waybar/theme.css" ]; then
      ${pkgs.coreutils}/bin/install -m 0644 ${waybarTheme themes.dark} "$config_dir/waybar/theme.css"
    else
      ${pkgs.coreutils}/bin/chmod u+w "$config_dir/waybar/theme.css"
    fi

    if [ ! -e "$config_dir/fuzzel/theme.ini" ]; then
      ${pkgs.coreutils}/bin/install -m 0644 ${fuzzelTheme themes.dark} "$config_dir/fuzzel/theme.ini"
    else
      ${pkgs.coreutils}/bin/chmod u+w "$config_dir/fuzzel/theme.ini"
    fi
  '';

  # Home Manager rewrites the dconf defaults on every activation; re-apply the
  # saved runtime choice so a rebuild does not reset a light/dark session.
  home.activation.themeApply = lib.hm.dag.entryAfter [ "writeBoundary" "dconfSettings" ] ''
    ${themeToggle}/bin/theme-toggle apply
  '';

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

    # Pinned to the default mode for X11/XWayland apps, which read
    # settings.ini. Wayland apps use the runtime gsettings values instead.
    theme = {
      name = themes.${defaultMode}.gtk;
      package = pkgs.gruvbox-gtk-theme;
    };

    iconTheme = {
      name = themes.${defaultMode}.icons;
      package = pkgs.gruvbox-plus-icons;
    };

    # Do not force a GTK4 CSS import: GTK4/libadwaita should follow the
    # runtime colour scheme (prefer-dark / default) instead.
    gtk4.theme = null;
  };

  # Starting values. `theme-toggle` changes these live with gsettings, which
  # GTK apps and libadwaita (via the appearance portal) pick up immediately.
  dconf.settings."org/gnome/desktop/interface" = {
    gtk-theme = themes.${defaultMode}.gtk;
    color-scheme = themes.${defaultMode}.colorScheme;
    icon-theme = themes.${defaultMode}.icons;
    cursor-theme = "Adwaita";
    cursor-size = 24;
  };

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
  };
}
