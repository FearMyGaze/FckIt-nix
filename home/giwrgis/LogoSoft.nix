
{ pkgs, lib, ... }:

let
  logoSoftLauncher = pkgs.writeShellScriptBin "logo-soft-comfort" ''
    set -euo pipefail

    bottles="${pkgs.bottles}/bin/bottles-cli"
    coreutils="${pkgs.coreutils}/bin"

    # Launch LOGO! normally when no project is supplied.
    if [ "$#" -eq 0 ]; then
      exec "$bottles" run \
        -b "Logo-Soft-Comfort" \
        -p "LOGOComfort"
    fi

    file="$1"

    if [ ! -f "$file" ]; then
      echo "Project file not found: $file" >&2
      exit 1
    fi

    # Accept only LOGO! project formats.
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
    # This ensures the hard link stays on the same filesystem.
    directory="$("$coreutils/dirname" -- "$file")"
    temp_dir="$("$coreutils/mktemp" -d --tmpdir="$directory" .logo-open.XXXXXX)"

    trap '"$coreutils/rm" -rf -- "$temp_dir"' EXIT

    # Create an ASCII-only hard link.
    alias_file="$temp_dir/project.$ext"
    "$coreutils/ln" -- "$file" "$alias_file"

    # Convert the Linux path to a Windows Z: path.
    windows_file="Z:$(printf '%s' "$alias_file" | ${pkgs.gnused}/bin/sed 's,/,\\,g')"

    # Use Windows ShellExecute with the temporary ASCII filename.
    command="cmd /c start /wait \"\" \"$windows_file\""
    echo "LINUX FILE: $file" >&2
    echo "ALIAS FILE: $alias_file" >&2
    echo "WINDOWS FILE: $windows_file" >&2

    "$bottles" shell \
      -b "Logo-Soft-Comfort" \
      -i "$command"
  '';
in
{

  home.packages = [
    logoSoftLauncher
  ];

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

  xdg.desktopEntries.logo-soft-comfort = {
    name = "Siemens LOGO! Soft Comfort";
    genericName = "PLC Programming";
    comment = "Open Siemens LOGO! Soft Comfort projects";
    exec = "${logoSoftLauncher}/bin/logo-soft-comfort %f";
    terminal = false;
    categories = [ "Development" "Engineering" ];
    mimeType = [
      "application/x-siemens-logo-lld"
      "application/x-siemens-logo-lsc"
    ];
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "application/x-siemens-logo-lld" = [ "logo-soft-comfort.desktop" ];
      "application/x-siemens-logo-lsc" = [ "logo-soft-comfort.desktop" ];
    };
  };
}
