{ config, ... }: {
  programs.foot = {
    enable = true;
    server.enable = true; # Launch windows via `footclient` for near-instant startup
    settings = {
      main = {
        font = "FiraCode Nerd Font:size=12.5";
        pad = "10x10";
        include = "${config.xdg.configHome}/foot/themes/noctalia";
      };
      csd = {
        preferred = "none";
      };
      scrollback = {
        lines = 10000;
      };
      cursor = {
        style = "beam";
      };
      colors-dark = {
        alpha = 0.91;
      };
      key-bindings = {
        clipboard-copy = "Control+Shift+c XF86Copy";
        clipboard-paste = "Control+Shift+v XF86Paste";
        primary-paste = "Shift+Insert";
        search-start = "Control+Shift+r";
        scrollback-up-line = "Control+Shift+k";
        scrollback-down-line = "Control+Shift+j";
        scrollback-up-page = "Control+Shift+i";
        scrollback-down-page = "Control+Shift+u";
        unicode-input = "none";
      };
    };
  };
}
