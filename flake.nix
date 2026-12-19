{
  description = "My NixOS system flake";

  outputs =
    { self, ... }@flakeInputs:
    let
      tackPins = import ./.tack;
      inputs = flakeInputs // tackPins;

      inherit (inputs)
        nixpkgs
        nixpkgs-unstable
        nvf
        home-manager
        ;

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
          ];
          extraSpecialArgs = {
            inherit nvfFN;
          };
        };

        sequoia = mkHost {
          hostname = "sequoia";
          routing = true;
          pkgsInput = nixpkgs;
          overlays = [
            (import ./overlays/unstable.nix { inherit nixpkgs-unstable; })
          ];
          extraSpecialArgs = {
            podImages = import ./pod-images.nix;
          };
        };

        juniper = mkHost {
          hostname = "juniper";
          system = "aarch64-linux";
          pkgsInput = nixpkgs;
          modules = [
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
        };
      };

      homeConfigurations = builtins.mapAttrs (target: config: mkHome target config) {
        "nic@lotus" = { };
        "nic@cedar" = { };
      };
    };
}
