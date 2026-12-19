{ self, ... }: {
  imports = [
    ./hardware-configuration.nix
    (self + /modules/pc/desktop)
    (self + /modules/pc/shared)
  ];

  hardware = {
    graphics.enable = true;
  };
  boot = {
    kernelModules = [
      "k10temp"
      "amdgpu"
    ];
  };

  # lets me ssh into desktop from laptop
  users.users.nic = {
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKwVDpKO0Stfm4abOjFjSBT0LbVJdwJJsqp7iOc9mzMI"
    ];
  };

  nix.settings.trusted-users = [
    "root"
    "nic"
  ];
}
