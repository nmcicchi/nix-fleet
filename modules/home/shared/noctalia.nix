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

      # ── Theme (v4: colorSchemes) ────────────────────────────────────────────
      theme = {
        mode = "dark";
        source = "wallpaper"; # v4 useWallpaperColors = true
        wallpaper_scheme = "m3-content"; # v4 generationMethod = "content"
        sync_color_scheme = true; # v4 syncGsettings = true

        # v4 "templates.activeTemplates". v5 template IDs may differ from v4;
        # check with `noctalia theme --list-templates` and adjust.
        # Not carried over: code, zenBrowser (look for community templates).
        templates = {
          enable_builtin_templates = true;
          builtin_ids = [
            # built in
            "Alacritty"
            "Btop"
            "Foot"
            "GTK 3"
            "GTK 4"
            "Niri"
            # community
            "zen-browser"
            "zed"
            "yazi"
            "vicinae"
            "steam"
            "neovim"
            "vscode"
            "fastfetch"
          ];
        };
      };

      # ── Location + weather ──────────────────────────────────────────────────
      location = {
        auto_locate = false;
        address = "Harrisonburg";
      };
      weather = {
        enabled = true;
        unit = "metric"; # v4 useFahrenheit = false
      };

      # ── Wallpaper ───────────────────────────────────────────────────────────
      wallpaper = {
        enabled = true;
        directory = self + "/assets/wallpapers";
        fill_mode = "crop";
        fill_color = "#000000";
        transition = [
          "fade"
          "disc"
          "stripes"
          "wipe"
          "pixel"
          "honeycomb"
        ];
        transition_duration = 1000;
        edge_smoothness = 0.05;

        automation = {
          enabled = true;
          interval_seconds = 3780;
          order = "random";
        };
      };

      # ── Bar ─────────────────────────────────────────────────────────────────
      bar.default = {
        position = "top";
        thickness = 40; # v4 density = "spacious"; tweak to taste
        background_opacity = 0.24;
        widget_spacing = 6;

        # v4 barType = "floating" (marginVertical/Horizontal = 3)
        margin_edge = 3;
        margin_ends = 3;
        concave_edge_corners = false; # needs margin_edge = 0, so off while floating

        # v4 showCapsule = true, capsuleOpacity = 1
        capsule = true;
        capsule_opacity = 1.0;

        # v4 screenOverrides: bar disabled on DP-3 and HDMI-A-1
        monitor = {
          "DP-3" = {
            match = "DP-3";
            enabled = false;
          };
          "HDMI-A-1" = {
            match = "HDMI-A-1";
            enabled = false;
          };
        };

        start = [
          "workspaces"
          "active_window"
          "group:sysmon"
        ];
        center = [
          "clock"
          "audio_visualizer"
        ];
        end = [
          "tray"
          "theme_mode"
          "privacy"
          "notifications"
          "battery"
        ];

        # v4 SystemMonitor (compact) showed cpu + temp + memory in one pill
        capsule_group = [
          {
            id = "sysmon";
            members = [
              "cpu"
              "ram"
            ];
          }
        ];
      };

      # ── Widgets ─────────────────────────────────────────────────────────────
      widget = {
        workspaces = {
          style = "regular";
          label_source = "id"; # v4 labelMode = "index"
          max_label_chars = 2; # v4 characterCount
          labels_only_when_occupied = true;
          hide_when_empty = false;
          pill_scale = 1; # v4 pillSize
          focused_color = "primary";
          occupied_color = "secondary";
          empty_color = "secondary";
          font_weight = 700;
        };

        active_window = {
          display = "icon_and_text";
          max_length = 145;
          title_scroll = "on_hover";
        };

        # v4 SystemMonitor split into one widget per stat (v5 sysmon = one stat)
        cpu = {
          type = "sysmon";
          stat = "cpu_usage";
        };
        ram = {
          type = "sysmon";
          stat = "ram_used";
        };

        clock = {
          format = "{:%H:%M %a, %b %d}";
          tooltip_format = "{:%H:%M %a, %b %d}";
          color = "primary";
          font_weight = 800;
        };

        audio_visualizer = {
          width = 150;
          color_1 = "primary";
          color_2 = "primary";
          show_when_idle = false; # v4 hideWhenIdle = true
        };

        tray = {
          drawer = true;
        };

        # v4 Battery displayMode "graphic-clean"
        battery = {
          display_mode = "graphic";
          show_label = false;
        };

        privacy = {
          hide_inactive = true;
        };
      };
    };
  };

  # Noctalia saves GUI changes to ~/.local/state/noctalia/settings.toml, which
  # loads AFTER config.toml and wins. Delete it at the start of every session so
  # this file is always the source of truth.
  systemd.user.tmpfiles.rules = [
    "r %S/noctalia/settings.toml"
  ];

  home.packages = with pkgs; [
    wl-clipboard
    cliphist
  ];
}
