{
  home-manager,
  self,
  inputs,
  term ? "foot",
}:
target:
{
  pkgs ? null,
  modules ? [ ],
  extraSpecialArgs ? { },
}:
let
  parsed = builtins.match "(.*)@(.*)" target;
  username = builtins.elemAt parsed 0;
  hostname = builtins.elemAt parsed 1;
  pkgs' = if pkgs != null then pkgs else self.nixosConfigurations.${hostname}.pkgs;
in
home-manager.lib.homeManagerConfiguration {
  pkgs = pkgs';
  modules = modules ++ [
    {
      home = {
        inherit username;
        homeDirectory = "/home/${username}";
        stateVersion = "26.05";
      };
    }
    ../modules/home/shared
    ../modules/home/${hostname}
  ];
  extraSpecialArgs = {
    inherit
      hostname
      username
      inputs
      self
      term
      ;

    loadModules = import ./load-modules.nix { inherit (pkgs') lib; };
  }
  // extraSpecialArgs;
}
