{
  loadModules,
  config,
  self,
  inputs,
  ...
}:
{
  imports = loadModules ./. ++ [ inputs.sops-nix.homeManagerModules.sops ];

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "nmcicchi";
        email = "nmcicchi@gmail.com";
        push.autoSetupRemote = true;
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
