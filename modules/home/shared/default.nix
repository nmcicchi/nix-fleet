{
  loadModules,
  config,
  self,
  inputs,
  pkgs,
  ...
}:
{
  imports = loadModules ./. ++ [ inputs.sops-nix.homeManagerModules.sops ];

  programs = {
    git = {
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
    gh = {
      enable = true;
      settings = {
        git_protocol = "ssh";
        prompt = "enabled";
      };
    };

    lazygit = {
      enable = true;
      settings = {
        git = {
          paging = {
            colorArg = "always";
            pager = "delta --paging=never";
          };
        };
      };
    };
  };

  sops = {
    defaultSopsFile = self + /secrets/laptop.yaml;
    age.keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
    defaultSymlinkPath = "${config.home.homeDirectory}/.local/share/sops/secrets";
    defaultSecretsMountPoint = "${config.home.homeDirectory}/.local/share/sops/secrets.d";
  };

  home.packages = with pkgs; [
    delta
  ];
}
