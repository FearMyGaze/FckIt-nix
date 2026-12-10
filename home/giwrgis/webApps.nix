{ pkgs, ... }:

{
  xdg.desktopEntries = {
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

    #Discord web app
    discord = {
      name = "Discord (Web)";
      genericName = "Messaging and Voice Chat";
      comment = "Discord in a crome app window";
      categories = [
        "Network"
        "InstantMessaging"
      ];
      exec = "${pkgs.google-chrome}/bin/google-chrome --app=https://discord.com/app --class=Discord";
      icon = "discord";
      terminal = false;
      settings.StartupWMClass = "Discord";
    };
  };
}
