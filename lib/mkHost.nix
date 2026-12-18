{ self, inputs }:
{
  hostname,
  routing ? false,
  system ? "x86_64-linux",
  overlays ? [ ],
  cudaSupport ? false,
  sops ? true,
  allowUnfree ? true,
  modules ? [ (self + /hosts/${hostname}) ],
  extraSpecialArgs ? { },
  pkgsInput,
}:
let
  fleetSettings = import ../fleet-settings.nix;
in
pkgsInput.lib.nixosSystem {
  inherit system;

  pkgs = import pkgsInput {
    inherit system overlays;
    config = {
      inherit cudaSupport allowUnfree;
      # from matrix-whatsapp
      permittedInsecurePackages = fleetSettings.${hostname}.permittedInsecurePackages or [ ];
    };
  };

  modules = [
    (self + /modules/shared)
    (self + /modules/custom)
  ]
  ++ pkgsInput.lib.optional sops inputs.sops-nix.nixosModules.default
  ++ modules;

  specialArgs = {
    inherit hostname self inputs;

    fleetSettings = if routing then fleetSettings else fleetSettings.${hostname} or { };

    networkSettings = fleetSettings.network;

    loadModules = import ./load-modules.nix { inherit (pkgsInput) lib; };
  }
  // extraSpecialArgs;
}
