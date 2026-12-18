{ self, ... }: {
  imports = [
    ./hardware-configuration.nix
    ./mounts.nix
    (self + /modules/server/tower)
    (self + /modules/server/shared)
  ];

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };
}
