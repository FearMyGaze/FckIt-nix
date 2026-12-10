{ pkgs, ... }:

let
  logoSoftLauncher = pkgs.writeShellScriptBin "logo-soft-comfort" ''
    if [ "$#" -eq 0 ]; then
      exec ${pkgs.bottles}/bin/bottles-cli run \
        --bottle "Logo-Soft-Comfort" \
        --program "LOGOComfort"
    fi

    file="$1"

    # Convert Linux path to Wine Z: drive path
    wine_file=$(printf 'Z:%s' "$file" | sed 's,/,\\,g')

    exec ${pkgs.bottles}/bin/bottles-cli run \
      --bottle "Logo-Soft-Comfort" \
      --program "LOGOComfort" \
      --args-replace "$wine_file"
  '';

in
{
  # Register Siemens LOGO! project file types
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

  # Desktop application
  xdg.desktopEntries.logo-soft-comfort = {
    name = "Siemens LOGO! Soft Comfort";
    genericName = "PLC Programming";
    comment = "Open Siemens LOGO! Soft Comfort projects";
    exec = "${logoSoftLauncher}/bin/logo-soft-comfort %f";
    terminal = false;
    categories = [
      "Development"
      "Engineering"
    ];
    mimeType = [
      "application/x-siemens-logo-lld"
      "application/x-siemens-logo-lsc"
    ];
  };

  # Default applications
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
