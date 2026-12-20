{
  lib,
  self,
  pkgs,
  ...
}:
{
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
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
    ];
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
  };

  services.hardware.bolt.enable = true;
}
