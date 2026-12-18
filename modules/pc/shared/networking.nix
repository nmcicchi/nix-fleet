_: {
  services.avahi = {
    enable = true;
    openFirewall = true;
    publish = {
      enable = true;
      #disable-publishing = false;
      #publish-addresses = true;
      #publish-workstation = true;
      addresses = true;
      workstation = true;
    };
  };
  networking.firewall.enable = true;
}
