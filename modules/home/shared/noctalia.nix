{
  self,
  inputs,
  pkgs,
  lib,
  ...
}:
{
  # Drop this once updated to 26.11
  imports = [
    (inputs.home-manager-unstable + "/modules/programs/noctalia")
  ];

  programs.noctalia = {
    enable = true;
    package = lib.mkDefault pkgs.unstable.noctalia;
    systemd.enable = lib.mkDefault false;
    checkConfig = true;

    settings = {
      colorSchemes = {
        darkMode = lib.mkDefault true;
        generationMethod = lib.mkDefault "content";
        useWallpaperColors = lib.mkDefault true;
      };

      location = {
        name = lib.mkDefault "Harrisonburg";
        useFahrenheit = lib.mkDefault false;
        weatherEnabled = lib.mkDefault true;
      };

      bar = {
        barType = lib.mkDefault "floating";
        density = lib.mkDefault "spacious";
        position = lib.mkDefault "top";
        backgroundOpacity = lib.mkDefault 0.24;
        widgetSpacing = lib.mkDefault 6;
        showCapsule = lib.mkDefault true;
        outerCorners = lib.mkDefault true;
        monitors = lib.mkDefault [
          "eDP-1"
          "DP-3"
          "HDMI-A-1"
        ];
        screenOverrides = lib.mkDefault [
          {
            enabled = false;
            name = "DP-3";
          }
          {
            enabled = false;
            name = "HDMI-A-1";
          }
        ];
        widgets = {
          left = lib.mkDefault [
            {
              id = "Workspace";
              labelMode = "index";
              focusedColor = "primary";
              occupiedColor = "secondary";
            }
            {
              id = "ActiveWindow";
              hideMode = "hidden";
              maxWidth = 145;
              showIcon = true;
              showText = true;
            }
            {
              id = "SystemMonitor";
              compactMode = true;
              showCpuUsage = true;
              showCpuTemp = true;
              showMemoryUsage = true;
            }
            {
              id = "plugin:catwalk";
              defaultSettings = {
                hideBackground = false;
                minimumThreshold = 10;
              };
            }
          ];
          center = lib.mkDefault [
            {
              id = "Clock";
              clockColor = "primary";
              formatHorizontal = "HH:mm ddd, MMM dd";
            }
            {
              id = "AudioVisualizer";
              colorName = "primary";
              hideWhenIdle = true;
              width = 150;
            }
          ];
          right = lib.mkDefault [
            {
              id = "Tray";
              drawerEnabled = true;
            }
            { id = "DarkMode"; }
            {
              id = "NotificationHistory";
              showUnreadBadge = true;
            }
            {
              id = "Battery";
              displayMode = "graphic-clean";
              hideIfNotDetected = true;
            }
            {
              id = "plugin:sticky-notes";
              defaultSettings = {
                githubGistId = "";
                githubToken = "";
                notes = "[]";
                syncEnabled = false;
              };
            }
            {
              id = "plugin:privacy-indicator";
              defaultSettings = {
                activeColor = "primary";
                camFilterRegex = "";
                enableToast = true;
                hideInactive = false;
                iconSpacing = 4;
                inactiveColor = "none";
                micFilterRegex = "";
                removeMargins = false;
              };
            }
            {
              id = "plugin:tailscale";
              defaultSettings = {
                compactMode = false;
                defaultPeerAction = "copy-ip";
                hideDisconnected = false;
                hideMullvadExitNodes = true;
                loginServer = "";
                pingCount = 5;
                refreshInterval = 5000;
                showIpAddress = true;
                showPeerCount = true;
                showSearchBar = false;
                sshUsername = "";
                taildropDownloadDir = "~/Downloads";
                taildropEnabled = true;
                taildropReceiveMode = "operator";
                terminalCommand = "";
              };
            }
          ];
        };
      };

      wallpaper = {
        enabled = lib.mkDefault true;
        automationEnabled = lib.mkDefault true;
        directory = lib.mkDefault (self + "/assets/wallpapers");
        randomIntervalSec = lib.mkDefault 3780;
        setWallpaperOnAllMonitors = lib.mkDefault true;
        wallpaperChangeMode = lib.mkDefault "random";
      };
    };
  };

  home.packages = with pkgs; [
    wl-clipboard
    cliphist
  ];
}
