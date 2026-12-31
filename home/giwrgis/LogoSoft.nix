
{ pkgs, lib, ... }:

let
  logoSoftLauncher = pkgs.writeShellScriptBin "logo-soft-comfort" ''
    set -euo pipefail

    bottles="${pkgs.bottles}/bin/bottles-cli"
    coreutils="${pkgs.coreutils}/bin"

    export LANG=el_GR.UTF-8
    export LC_ALL=el_GR.UTF-8

    # Normal startup: no project file supplied.
    # Also handle an empty/dummy argument passed by a desktop launcher.
    # `--args-replace` drops any stored program arguments from the Bottles
    # bottle, so LOGO! is not started with a stray file argument (e.g. ".").
    if [ "$#" -eq 0 ] || [ -z "''${1:-}" ] || [ "$1" = "." ]; then
      exec "$bottles" run \
        --args-replace \
        -b "Logo-Soft-Comfort" \
        -p "LOGOComfort"
    fi

    file="$1"

    # Check that the supplied project exists.
    if [ ! -f "$file" ]; then
      echo "LOGO! project file not found: $file" >&2
      exit 1
    fi

    # Accept only supported LOGO! project formats.
    ext="''${file##*.}"
    ext="$(printf '%s' "$ext" | tr '[:upper:]' '[:lower:]')"

    case "$ext" in
      lsc|lld) ;;
      *)
        echo "Unsupported LOGO! project format: $ext" >&2
        exit 1
        ;;
    esac

    # Create a temporary directory beside the original project.
    directory="$("$coreutils/dirname" -- "$file")"

    temp_dir="$("$coreutils/mktemp" \
      -d \
      --tmpdir="$directory" \
      .logo-open.XXXXXX)"

    trap '"$coreutils/rm" -rf -- "$temp_dir"' EXIT

    # Create an ASCII-only hard link.
    alias_file="$temp_dir/project.$ext"

    "$coreutils/ln" -- "$file" "$alias_file"

    # Convert Linux path to Windows Z: path.
    windows_file="Z:$(printf '%s' "$alias_file" | ${pkgs.gnused}/bin/sed 's,/,\\,g')"

    # Open project through Windows ShellExecute.
    command="cmd /c start /wait \"\" \"$windows_file\""

    "$bottles" shell \
      -b "Logo-Soft-Comfort" \
      -i "$command"
  '';

in
{
  # Expose the launcher to desktop-entries.nix so the .desktop entry can
  # reference the same package without duplicating the script.
  _module.args.logoSoftLauncher = logoSoftLauncher;

  # Install the launcher.
  home.packages = [
    logoSoftLauncher
  ];

  # Register Siemens LOGO! project MIME types.
  xdg.dataFile."mime/packages/logo-soft-comfort.xml".text = ''
    <?xml version="1.0" encoding="UTF-8"?>
    <mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">

      <mime-type type="application/x-siemens-logo-lld">
        <comment>Siemens LOGO! LLD Project</comment>
        <glob pattern="*.lld"/>
      </mime-type>

      <mime-type type="application/x-siemens-logo-lsc">
        <comment>Siemens LOGO! LSC Project</comment>
        <glob pattern="*.lsc"/>
      </mime-type>

    </mime-info>
  '';

  # Set LOGO! Soft Comfort as the default project handler. The hidden project
  # entry receives `%f`; the visible Fuzzel entry starts the app with no file.
  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      "application/x-siemens-logo-lld" = [
        "logo-soft-comfort-project.desktop"
      ];

      "application/x-siemens-logo-lsc" = [
        "logo-soft-comfort-project.desktop"
      ];
    };
  };

  # Bottles can create its own menu shortcut (for example
  # `bottles-Logo-Soft-Comfort-LOGOComfort.desktop`). Remove those duplicates
  # so Fuzzel only shows the launcher defined in desktop-entries.nix.
  home.activation.removeLogoSoftBottlesShortcut =
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      apps_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/applications"
      if [ -d "$apps_dir" ]; then
        for entry in "$apps_dir"/*.desktop; do
          [ -e "$entry" ] || continue
          case "$(${pkgs.coreutils}/bin/basename -- "$entry")" in
            logo-soft-comfort.desktop|logo-soft-comfort-project.desktop)
              continue
              ;;
          esac
          if ${pkgs.gnugrep}/bin/grep -qF 'bottles' "$entry" &&
             ${pkgs.gnugrep}/bin/grep -qF 'Logo-Soft-Comfort' "$entry" &&
             ${pkgs.gnugrep}/bin/grep -qF 'LOGOComfort' "$entry"; then
            ${pkgs.coreutils}/bin/rm -f -- "$entry"
          fi
        done
      fi
    '';
}
