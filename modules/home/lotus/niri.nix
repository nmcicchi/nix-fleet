{ ... }: {
  programs.niri.settings = {
    binds = {
      "Mod+Escape" = {
        action.toggle-keyboard-shortcuts-inhibit = { };
        allow-inhibiting = false;
      };
    };
  };
}
