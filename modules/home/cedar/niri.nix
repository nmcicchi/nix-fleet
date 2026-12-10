{ lib, ... }:
{
  programs.niri.settings = {
    #input.keyboard.xkb.options = "caps:swapescape,altwin:swap_alt_win";
    input.keyboard.xkb.options = "";

    outputs = {
      # Keep dummy HDMI off during normal niri usage
      "DP-3" = {
        enable = false;
        # Optional: uncomment and match exact mode from `niri msg outputs`
        # mode = "1920x1080@120.000";
      };
    };

    binds = {
      # Emergency fallback: restore main display and turn off dummy plug
      "Mod+Alt+M".action.spawn = [
        "sh"
        "-c"
        "niri msg output HDMI-A-1 on && sleep 0.5 && niri msg output DP-3 off"
      ];
    };

    window-rules = lib.mkAfter [
      {
        matches = [
          { app-id = "^marvelrivals\\.exe$"; }
          { app-id = "^steam_app_2767030$"; }
          { title = "^Marvel Rivals"; }
        ];

        #variable-refresh-rate = true;
        open-fullscreen = true;
        clip-to-geometry = true;
      }
    ];
  };
}
