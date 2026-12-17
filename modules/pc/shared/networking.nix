_: {
  services.avahi = {
    enable = true;
    openFirewall = true;
    publish = {
      disable-publishing = false;
      publish-addresses = true;
      publish-workstation = true;
    };
  };
  networking.firewall.enable = true;
}
