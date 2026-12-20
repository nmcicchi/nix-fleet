{ lib, ... }: {
  programs.niri.settings = {
    binds = {
      "Mod+Escape" = lib.mkForce {
        action.toggle-keyboard-shortcuts-inhibit = { };
        allow-inhibiting = false;
      };
    };
  };
}
