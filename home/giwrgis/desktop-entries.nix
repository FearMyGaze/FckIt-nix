{ pkgs, logoSoftLauncher, ... }:
{
  xdg.desktopEntries = {
    btop = {
      name = "btop++";
      genericName = "System Monitor";
      comment = "System resource monitor";
      exec = "ghostty -e btop";
      terminal = false;
      type = "Application";
      icon = "btop";
      categories = [
        "System"
        "Monitor"
      ];
      settings = {
        Keywords = "system;process;task;";
      };
    };

    # Spotify Web App
    spotify-web = {
      name = "Spotify (Web)";
      genericName = "Music Streaming";
      comment = "Spotify web player in a Chrome app window";
      categories = [
        "AudioVideo"
        "Audio"
        "Player"
        "Network"
      ];
      exec = "${pkgs.google-chrome}/bin/google-chrome --app=https://open.spotify.com --class=Spotify";
      icon = "google-chrome";
      terminal = false;
      settings.StartupWMClass = "Spotify";
    };

    # ChatGPT Web App
    chatgpt-web = {
      name = "ChatGPT (Web)";
      genericName = "AI Chat";
      comment = "ChatGPT in a Chrome app window";
      categories = [
        "Network"
        "Utility"
      ];
      exec = "${pkgs.google-chrome}/bin/google-chrome --app=https://chatgpt.com --class=ChatGPT";
      icon = "google-chrome";
      terminal = false;
      settings.StartupWMClass = "ChatGPT";
    };

    # Discord web app
    discord = {
      name = "Discord (Web)";
      genericName = "Messaging and Voice Chat";
      comment = "Discord in a Chrome app window";
      categories = [
        "Network"
        "InstantMessaging"
      ];
      exec = "${pkgs.google-chrome}/bin/google-chrome --app=https://discord.com/app --class=Discord";
      icon = "discord";
      terminal = false;
      settings.StartupWMClass = "Discord";
    };

    # Siemens LOGO! Soft Comfort
    #
    # The visible launcher intentionally has no `%f`/`%u`: Fuzzel launches it
    # with no file argument, so the launcher should just start the app.
    logo-soft-comfort = {
      name = "Siemens LOGO! Soft Comfort V8.4";
      genericName = "PLC Programming";
      comment = "Siemens LOGO! Soft Comfort";
      exec = "${logoSoftLauncher}/bin/logo-soft-comfort";
      icon = "applications-engineering";
      terminal = false;
      startupNotify = false;
      type = "Application";
      categories = [
        "Development"
        "Engineering"
      ];
    };

    # Hidden MIME handler used only when opening a `.lld`/`.lsc` project.
    logo-soft-comfort-project = {
      name = "Siemens LOGO! Soft Comfort V8.4 (Project)";
      genericName = "PLC Programming";
      comment = "Open a Siemens LOGO! Soft Comfort project";
      exec = "${logoSoftLauncher}/bin/logo-soft-comfort %f";
      icon = "applications-engineering";
      terminal = false;
      startupNotify = false;
      noDisplay = true;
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
  };
}
