{ lib, config, pkgs, ... }: {
  home.packages = [ pkgs.papirus-icon-theme ];

  programs.vicinae = {
    enable = true;
    systemd = {
      enable = true;
      autoStart = true;
    };

    settings = {
      theme = {
        light = {
          name = "noctalia-light";
          icon_theme = config.gtk.iconTheme.name;
        };
        dark = {
          name = "noctalia-dark";
          icon_theme = config.gtk.iconTheme.name;
        };
      };

      launcher_window = {
        size = {
          width = 770;
          height = 480;
        };
        client_side_decorations = {
          enabled = false;
          border_width = 1;
          shadow_size = 12;
        };
        layer_shell = {
          enabled = true;
          keyboard_interactivity = "exclusive";
          layer = "top";
        };
        compact_mode = {
          enabled = false;
        };
        # This is deprecated so its set to false cause its true by default for some reason
        blur = {
          enabled = false;
        };
        opacity = 0.85;
        material = "auto";
      };
      font = {
        rendering = "native";
        normal = {
          family = "auto";
        };
      };

      escape_key_behavior = "close_window";
      close_on_focus_loss = true;
      pop_to_root_on_close = true;
      keybinding = "vim";
    };
  };

  programs.niri.settings = {
    binds."Mod+R" = lib.mkForce {
      hotkey-overlay.title = "Open vicinae launcher";
      action.spawn = [
        "vicinae"
        "toggle"
      ];
    };
    spawn-at-startup = lib.mkAfter [
      {
        command = [
          "sh"
          "-c"
          "systemctl --user import-environment XDG_DATA_DIRS XDG_CONFIG_HOME XDG_DATA_HOME && systemctl --user restart vicinae"
        ];
      }
    ];
  };
}
