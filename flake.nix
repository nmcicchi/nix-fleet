{
  description = "My NixOS system flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      #inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager-unstable = {
      url = "github:nix-community/home-manager";
      flake = false;
    };

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    noctalia-plugins = {
      url = "github:noctalia-dev/official-plugins";
      flake = false;
    };

    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/main";

    impermanence.url = "github:nix-community/impermanence";

    silentSDDM = {
      url = "github:uiriansan/SilentSDDM";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak = {
      url = "github:gmodena/nix-flatpak/";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    monique = {
      url = "github:ToRvaLDz/monique";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      nvf,
      home-manager,
      ...
    }@inputs:
    let

      nvfFN = (import ./nvf/nvFN.nix { inherit nvf; }).nvfFN;
      mkHost = import ./lib/mkHost.nix { inherit self inputs; };
      mkHome = import ./lib/mkHome.nix { inherit home-manager self inputs; };

    in
    {
      templates = {
        # initialize a devenv with
        # nix flake init -t ~/nix-fleet#java
        # direnv allow
        java = {
          path = ./devFlakes/java;
          description = "CS Java Dev Environment with devenv, direnv, and Checkstyle";
        };
        jupyter = {
          path = ./devFlakes/jupyter;
          description = "Jupyter dev environment with devenv, and direnv";
        };
        javascript = {
          path = ./devFlakes/javascript;
          description = "Javascript dev environment with devenv, direnv, and zed settings";
        };
        scad = {
          path = ./devFlakes/openSCAD;
          description = "openSCAD dev environment with scad, admesh, and prusa slicer";
        };
        network = {
          path = ./devFlakes/network;
          description = "scripts for analyzing network traffic on a remote device";
        };
        roblox = {
          path = ./devFlakes/roblox;
          description = "Rojo and luau dev environment for roblox";
        };
      };

      nixosConfigurations = {
        installer = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./modules/iso.nix
          ];
          specialArgs = { inherit inputs; };
        };

        lotus = mkHost {
          hostname = "lotus";
          pkgsInput = nixpkgs;
          overlays = [
            (import ./overlays/steam.nix)
            (import ./overlays/unstable.nix { inherit nixpkgs-unstable; })
            (import ./overlays/packages.nix { inherit inputs; })
          ];
          modules = [
            ./modules/pc/laptop
            ./modules/pc/shared
          ];
          extraSpecialArgs = {
            inherit nvfFN;
          };
        };

        cedar = mkHost {
          hostname = "cedar";
          pkgsInput = nixpkgs;
          overlays = [
            (import ./overlays/unstable.nix { inherit nixpkgs-unstable; })
            (import ./overlays/packages.nix { inherit inputs; })
          ];
          modules = [
            ./modules/pc/shared
            ./modules/pc/desktop
          ];
          extraSpecialArgs = {
            inherit nvfFN;
          };
        };

        sequoia = mkHost {
          hostname = "sequoia";
          routing = true;
          pkgsInput = nixpkgs;
          modules = [
            ./modules/server/tower
            ./modules/server/shared
          ];
          overlays = [
            (import ./overlays/unstable.nix { inherit nixpkgs-unstable; })
          ];
        };

        juniper = mkHost {
          hostname = "juniper";
          system = "aarch64-linux";
          pkgsInput = nixpkgs;
          modules = [
            ./modules/server/assistant
            ./modules/server/pis
            ./modules/server/shared

            # makes it so can build sd images
            ({ modulesPath, ... }: {
              imports = [
                "${modulesPath}/installer/sd-card/sd-image-aarch64.nix"
              ];
            })
          ];
        };

        # special case for rowan on raspi 5 pain in my ass
        rowan = inputs.nixos-raspberrypi.lib.nixosSystem {
          specialArgs = {
            inherit self inputs;
            hostname = "rowan";
            fleetSettings = (import ./fleet-settings.nix).rowan or { };
            networkSettings = (import ./fleet-settings.nix).network;
            loadModules = import ./lib/load-modules.nix { inherit (nixpkgs) lib; };
          };
          modules = [
            ./modules/shared
            ./modules/custom
            ./modules/server/dashboard
            ./modules/server/pis
            inputs.sops-nix.nixosModules.default
          ]
          ++ (with inputs.nixos-raspberrypi.nixosModules; [
            raspberry-pi-5.base
            trusted-nix-caches
            sd-image
          ]);
        };

        aspen = mkHost {
          hostname = "aspen";
          pkgsInput = nixpkgs;
          cudaSupport = true;
          modules = [
            ./modules/server/ai
            ./modules/server/shared
          ];
        };
      };

      homeConfigurations = builtins.mapAttrs (target: config: mkHome target config) {
        "nic@lotus" = {
          modules = [
            inputs.sops-nix.homeManagerModules.sops
          ];
        };
        "nic@cedar" = {
          modules = [
            # does this do anything? I dont think so
            inputs.sops-nix.homeManagerModules.sops
          ];
        };
      };
    };
}
