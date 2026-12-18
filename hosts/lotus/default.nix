{ lib, self, ... }: {
  imports = [
    ./hardware-configuration.nix
    (self + /modules/pc/laptop)
    (self + /modules/pc/shared)
  ];
  users.users.nic.extraGroups = lib.mkMerge [
    [
      "networkmanager"
      "wireshark"
    ]
  ];

  services.hardware.bolt.enable = true;
}
