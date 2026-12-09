{
  loadModules,
  config,
  self,
  ...
}:
{
  imports = loadModules ./.;

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "nmcicchi";
        email = "nmcicchi@gmail.com";
      };
      init.defaultBranch = "main";
    };
  };

  sops = {
    defaultSopsFile = self + /secrets/laptop.yaml;
    age.keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
    defaultSymlinkPath = "${config.home.homeDirectory}/.local/share/sops/secrets";
    defaultSecretsMountPoint = "${config.home.homeDirectory}/.local/share/sops/secrets.d";
  };
}
