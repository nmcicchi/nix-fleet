{
  self,
  config,
  pkgs,
  lib,
  ...
}:
{

  programs.noctalia = {
    enable = true;
    package = pkgs.unstable.noctalia;
    systemd.enable = lib.mkDefault false;
    checkConfig = true;

    settings = {

      # ── Theme ────────────────────────────────────────────
      theme = {
        mode = "dark";
        source = "wallpaper";
        wallpaper_scheme = "m3-content";
        sync_color_scheme = true;

        templates = {
          enable_builtin_templates = true;
          builtin_ids = [
            # built in
            "alacritty"
            "btop"
            "foot"
            "gtk3"
            "gtk4"
            "niri"
          ];

          enable_community_templates = true;
          community_ids = [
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
        directory = "~/nix-fleet/assets/wallpapers"; # cant be a symlink because wallhaven needs write permissions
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

        capsule = true;
        capsule_opacity = 1.0;

        start = [
          "workspaces"
          "active_window"
          "group:sysmon"
          "cat"
        ];
        center = [
          "bongocat"
          "clock"
          "audio_visualizer"
        ];
        end = [
          "tailnet"
          "nixos-updates"
          "tray"
          "wallpaper"
          "privacy"
          "notifications"
          "battery"
        ];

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

      # --- Launcher ----------------------------------------------------------
      shell = {
        panel = {
          launcher_placement = "floating";
          launcher_position = "top_center";
          open_near_click_launcher = false;
          open_near_click_control_center = true;
        };

        launcher = {
          layout = "full";
          default_view = "all";
          search_position = "bottom";
          provider_prefix = "/";
          providers = {
            calculator = {
              prefix = "calc";
              global = true;
            };
            emoji = {
              prefix = "emo";
            };
            panels = {
              prefix = "pan";
            };
            session = {
              prefix = "session";
              global = false;
            };
            wallpaper = {
              prefix = "wall";
            };
            windows = {
              prefix = "win";
            };
          };
        };
      };

      # --- Control Center ----------------------------------------------------
      control_center = {
        sidebar = "compact";
        width = 700;
        show_shortcut_labels = true;
        show_session_button = true;
        hidden_tabs = [ ];
        media = {
          show_visualizer = true;
        };

        shortcuts = [
          { type = "wifi"; }
          { type = "bluetooth"; }
          { type = "dnd"; }
          { type = "notification"; }
          { type = "wallpaper"; }
          { type = "noctalia/wallhaven:shortcut"; }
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
          show_when_idle = false;
        };

        tray = {
          drawer = true;
        };

        battery = {
          display_mode = "graphic";
          show_label = false;
        };

        privacy = {
          hide_inactive = true;
        };

        wallpaper = { };

        # Community plugins
        tailnet = {
          type = "rylos/tailnet:bar";
          # Optional bar-widget settings supported by rylos/tailnet:
          show_count = true;
          show_ip = false;
          hide_not_installed = false;
        };

        nixos-updates = {
          type = "dmopp/nixos-updates:updates";
          show_count = true;
          show_zero = false;
          hide_when_up_to_date = false;
        };

        bongocat = {
          type = "noctalia/bongocat:cat";
        };

        cat = {
          type = "dotnetrob/cat:cat";
        };
      };

      # --- Plugins -----------------------------------------------------------
      plugins = {
        auto_update = "none";
        enabled = [
          "rylos/tailnet"
          "dmopp/nixos-updates"
          "noctalia/bongocat"
          "dotnetrob/cat"
          "knyrps/nix-search"
          "blackbartblues/audio-switcher"
          "rylos/remmina"
          "weinguyen/shell-command"
          "notfinaldev/web-search"
          "cleboost/zed-provider"
          "noctalia/wallhaven"
        ];
      };

      plugin_settings = {
        "dmopp/nixos-updates" = {
          flake_dir = "~/nix-fleet";
          check_interval_hours = 6;
        };

        "notfinaldev/web-search" = {
          provider = "brave";
          search_priority = "relevance";
          links = [
            "GitHub. https://github.com"
            "NixOS Search. https://search.nixos.org"
            "Tailscale Admin. https://login.tailscale.com/admin/machines"
            "YouTube. https://www.youtube.com"
            "Gemini. https://gemini.google.com"
            "Chat. https://chatgpt.com"
            "Claude. https://claude.ai"
            "Home. https://homeassistant.home"
          ];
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

  sops.secrets.wallhaven_key = { };

  home = {
    # api injection
    activation.noctaliaWallhavenKey = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      key_file=${lib.escapeShellArg config.sops.secrets.wallhaven_key.path}
      cfg_file="$HOME/.config/noctalia/config.toml" # adjust to your module's output path

      if [ -r "$key_file" ] && [ -f "$cfg_file" ]; then
        key=$(tr -d '\r\n' < "$key_file")
        # Replace or append inside [plugin_settings."noctalia/wallhaven"] via Python/tomlkit
        # or a small staged copy so you aren't mutating a /nix/store symlink directly.
      fi
    '';

    packages = with pkgs; [
      nix-search-tv # required for nix-search plugin
      libpulseaudio # required for audio switcher
      bluez # required for audio switcher
      sqlite # required for zed projects plugin
      cliphist
      wl-clipboard
      imagemagick # required for wallhaven
    ];
  };
}
