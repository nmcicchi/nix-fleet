{
  inputs,
  pkgs,
  self,
  lib,
  ...
}:

{
  # drop this once updated to 26.11
  imports = [
    "${inputs.home-manager-unstable}/modules/programs/noctalia.nix"
  ];

  programs.noctalia = {
    enable = true;
    # programs.noctalia.settings accepts a Nix attrset (converted to TOML)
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
        monitors = lib.mkDefault [
          "eDP-1"
          "DP-3"
          "HDMI-A-1"
        ];
        widgets = {
          left = [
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
          ];
          center = [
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
          right = [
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
          ];
        };
      };

      wallpaper = {
        enabled = lib.mkDefault true;
        automationEnabled = lib.mkDefault true;
        directory = lib.mkDefault self + "/nix-fleet/assets/wallpapers";
        randomIntervalSec = lib.mkDefault 3780;
        setWallpaperOnAllMonitors = lib.mkDefault true;
        wallpaperChangeMode = lib.mkDefault "random";
      };
    };

    # Add any CLI dependencies your plugins shell out to
    extraPackages = with pkgs; [
      wl-clipboard
      cliphist
    ];

    plugins = {
      sources = lib.mkDefault [
        {
          enabled = true;
          name = "Noctalia Official Plugins";
          path = "${inputs.noctalia-plugins}";
        }
      ];

      states = {
        catwalk.enabled = lib.mkDefault true;
        privacy-indicator.enabled = lib.mkDefault true;
        sticky-notes.enabled = lib.mkDefault true;
        tailscale.enabled = lib.mkDefault true;
        web-search.enabled = lib.mkDefault true;
      };
    };
  };
}
