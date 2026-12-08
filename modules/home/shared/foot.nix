_: {
  programs.foot = {
    enable = true;
    server.enable = true; # Optional: super fast startup via footclient
    settings = {
      main = {
        font = "FiraCode Nerd Font:size=12.5";
        pad = "10x10";
      };
      scrollback = {
        lines = 10000;
      };
      cursor = {
        style = "beam";
      };
      colors = {
        alpha = 0.91;
      };
    };
  };
}
