
{ pkgs, lib, ... }:

let
  logoSoftLauncher = pkgs.writeShellScriptBin "logo-soft-comfort" ''
    set -euo pipefail

    bottles="${pkgs.bottles}/bin/bottles-cli"
    coreutils="${pkgs.coreutils}/bin"

    export LANG=el_GR.UTF-8
    export LC_ALL=el_GR.UTF-8

    # Normal startup: no project file supplied.
    # Also handle an empty argument passed by a desktop launcher.
    if [ "$#" -eq 0 ] || [ -z "''${1:-}" ]; then
      exec "$bottles" run \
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

  # Fuzzel application launcher entry.
  xdg.desktopEntries.logo-soft-comfort = {
    name = "Siemens LOGO! Soft Comfort V8.4";
    genericName = "PLC Programming";
    comment = "Siemens LOGO! Soft Comfort";

    exec = "${logoSoftLauncher}/bin/logo-soft-comfort %f";

    icon = "applications-engineering";

    terminal = false;
    startupNotify = false;
    type = "Application";

    categories = [
      "Development"
      "Engineering"
    ];

    mimeType = [
      "application/x-siemens-logo-lld"
      "application/x-siemens-logo-lsc"
    ];
  };

  # Set LOGO! Soft Comfort as the default project handler.
  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      "application/x-siemens-logo-lld" = [
        "logo-soft-comfort.desktop"
      ];

      "application/x-siemens-logo-lsc" = [
        "logo-soft-comfort.desktop"
      ];
    };
  };
}
