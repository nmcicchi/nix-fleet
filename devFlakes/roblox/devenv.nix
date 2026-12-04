{ pkgs, ... }: {
  packages = with pkgs; [
    rojo
    luau-lsp
    stylua
    selene
  ];

  processes.rojo-serve = {
    exec = "rojo serve default.project.json";
  };

  enterShell = ''
    echo "Roblox/Luau environment ready (rojo, luau-lsp, stylua, selene)"
  '';
}
