{
  fleetSettings,
  pkgs,
  podImages,
  self,
  ...
}:
let
  user = "home-automation";
  cfg = fleetSettings.sequoia.users.${user};

  # container UID N (N >= 1) == subStart + N - 1.
  mosqHostId = toString (cfg.subStart + 1883 - 1); # eclipse-mosquitto runs as uid 1883
  hassUid = toString cfg.uid; # HA runs as container root
  z2mHostId = toString cfg.uid; # z2m runs as container root

  mqttPort = toString fleetSettings.sequoia.ports.mosquitto;
  z2mPort = toString fleetSettings.sequoia.ports.zigbee;

  persistDir = "/var/lib/${user}";
  appdataDir = "/appdata/services/${user}";

  mosquittoConf = pkgs.writeText "mosquitto.conf" ''
    listener 1883 0.0.0.0
    allow_anonymous true
  '';

  z2mConf = pkgs.writeText "configuration.yaml" ''
    version: 5
    mqtt:
      base_topic: zigbee2mqtt
      server: mqtt://127.0.0.1:${mqttPort}
    serial:
      port: /dev/ttyACM0
      adapter: zstack
    advanced:
      log_level: info
      channel: 11
      network_key: GENERATE
      pan_id: GENERATE
      ext_pan_id: GENERATE
      enable_external_js: false
    frontend:
      enabled: true
      host: 127.0.0.1
      port: ${z2mPort}
    homeassistant:
      enabled: true
    onboarding: false
  '';
in
{
  imports = [
    (import (self + /lib/mkPod.nix) {
      name = user;
      inherit (cfg) uid subStart subCount;
    })
  ];

  # Give the rootless user access to host serial devices
  users.users.${user}.extraGroups = [ "dialout" ];

  # Config & coordinator state -> impermanence
  environment.persistence."/persist" = {
    directories = [
      {
        directory = "${persistDir}/home-assistant";
        user = user;
        group = user;
        mode = "0750";
      }
      {
        directory = "${persistDir}/zigbee2mqtt";
        user = user;
        group = user;
        mode = "0750";
      }
      {
        directory = "${persistDir}/mosquitto";
        user = user;
        group = user;
        mode = "0750";
      }
    ];
  };

  virtualisation.oci-containers = {
    backend = "podman";

    containers = {
      homeassistant = {
        podman.user = user;
        image = podImages.homeassistant;
        pull = "missing";
        autoStart = true;
        extraOptions = [
          "--network=host"
          "--privileged"
          "--cap-add=NET_ADMIN"
          "--cap-add=NET_RAW"
        ];
        volumes = [
          "${persistDir}/home-assistant:/config"
          "${appdataDir}/recorder:/config/db"
          "/etc/localtime:/etc/localtime:ro"
          "/run/dbus:/run/dbus:ro"
        ];
        environment = {
          TZ = toString fleetSettings.network.tz;
        };
      };

      mosquitto = {
        podman.user = user;
        image = podImages.mosquitto;
        pull = "missing";
        autoStart = true;
        ports = [
          "127.0.0.1:${mqttPort}:1883"
        ];
        volumes = [
          "${appdataDir}/mosquitto/data:/mosquitto/data"
          "${persistDir}/mosquitto/log:/mosquitto/log"
          "${mosquittoConf}:/mosquitto/config/mosquitto.conf:ro"
        ];
      };

      zigbee2mqtt = {
        podman.user = user;
        image = "ghcr.io/koenkk/zigbee2mqtt:latest";
        pull = "newer";
        autoStart = true;
        extraOptions = [
          "--network=host"
          # keep `dialout` so /dev/ttyACM0 is accessible (requires crun)
          "--group-add=keep-groups"
        ];
        volumes = [
          "${persistDir}/zigbee2mqtt:/app/data"
          "/run/udev:/run/udev:ro"
        ];
        devices = [
          "/dev/serial/by-id/usb-SONOFF_SONOFF_Dongle_Plus_CC2674P10_90352febbffef01197d3f41f364a576b-if00-port0:/dev/ttyACM0"
        ];
        environment = {
          TZ = toString fleetSettings.network.tz;
        };
        dependsOn = [
          "mosquitto"
        ];
      };
    };
  };

  systemd.tmpfiles.rules = [
    "d ${persistDir} 0755 root root -"
    "d /appdata/services 0755 root root -"
    "d ${appdataDir} 0755 root root -"

    "d ${persistDir}/home-assistant 0750 ${hassUid} ${hassUid} -"
    "d ${appdataDir}/recorder 0750 ${hassUid} ${hassUid} -"

    "d ${persistDir}/mosquitto 0750 ${mosqHostId} ${mosqHostId} -"
    "d ${persistDir}/mosquitto/log 0750 ${mosqHostId} ${mosqHostId} -"
    "d ${appdataDir}/mosquitto 0750 ${mosqHostId} ${mosqHostId} -"
    "d ${appdataDir}/mosquitto/data 0750 ${mosqHostId} ${mosqHostId} -"

    "d ${persistDir}/zigbee2mqtt 0750 ${z2mHostId} ${z2mHostId} -"
    "C ${persistDir}/zigbee2mqtt/configuration.yaml 0644 ${z2mHostId} ${z2mHostId} - ${z2mConf}"
  ];

  my.reverseProxy = {
    vhosts = {
      homeassistant = {
        enable = true;
        websockets = true;
      };
      zigbee.enable = true;
    };
    tls.enable = true;
  };

  networking.firewall.allowedTCPPorts = [ fleetSettings.sequoia.ports.homeassistant ];
}
