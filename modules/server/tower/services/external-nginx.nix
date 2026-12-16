{ fleetSettings, ... }: {
  my.reverseProxy = {
    vhosts = {
      librechat = {
        enable = true;
        websockets = true;
        targetHost = fleetSettings.aspen.lan;
        targetPort = fleetSettings.aspen.ports.librechat;
      };
    };
    tls.enable = true;
  };
}
