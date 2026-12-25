# This file creates network variables
# note that tailscale address are not static and may be outdated
{
  sequoia = {
    lan = "192.168.5.100";
    tail = "100.118.111.62"; # this is critical for adguard to work
    shim = "192.168.6.200";

    users = {
      hypermind = {
        uid = 1002;
        subStart = 100000;
        subCount = 65536;
      };
      torrent = {
        uid = 1001;
        subStart = 165536;
        subCount = 65536;
      };
      matter = {
        uid = 1003;
        subStart = 231072;
        subCount = 65536;
      };
      home-automation = {
        uid = 1004;
        subStart = 296608;
        subCount = 65536;
      };
      library = {
        uid = 1005;
        subStart = 362144;
        subCount = 65536;
      };
      flaresolverr = {
        uid = 1006;
        subStart = 427680;
        subCount = 65536;
      };
    };
    containers = {
      searxng = "192.168.5.101";
      tail-torrent = "100.111.245.115";
      mc-ts = {
        lan = "192.168.5.102";
        router = "192.168.5.103";
      };
    };

    ports = {
      # Media Server
      navidrome = 4533;
      sabnzbd = 8085;
      lidarr = 8686;
      prowlarr = 9696;
      syncthing = 22000; # hardcoded atm
      kavita = 5000;
      cwa = 8083;
      qbit = 8088;
      flaresolverr = 8191;

      #Home home-automation
      homeassistant = 8123; # forced cause docker
      mosquitto = 1883;
      zigbee = 8125;
      matter = 5580;

      # Infrastructure
      prometheus = {
        exporter = 9100;
        service = 9090;
      };
      grafana = 3000;
      glances = 61208;
      nginx = 80;
      adguard = {
        web = 3080;
        dns = 53;
      };
      ntfy = 2586;
      # Others
      hypermind = 3001;
      hyperswarm = 3002;
      matrix = 6167;
      whatsapp = 29318;
    };

    # matrix-whatsapp uses this package because it is written in go not rust
    permittedInsecurePackages = [ "olm-3.2.16" ];

  };

  juniper = {
    lan = "192.168.5.99";
    wifi = "192.168.5.98";
    tail = "100.108.233.1";

    ports = {
      prometheus = 9100;
      adguard = {
        http = 3080;
        dns = 53;
      };
    };
  };

  rowan = {
    lan = "192.168.5.89";
    wifi = "192.168.5.88";

    ports = {
      glances = 61208;
      prometheus = 9100;
    };
  };

  aspen = {
    lan = "192.168.5.79";
    wifi = "192.168.5.78";
    ports = {
      ollama = 11434;
      librechat = 3080;
      mongodb = 27017; # this is hardcoded in laptop.yaml (??)
      whisper = 10300;
      piper = 10200;
      wakeWord = 10400;
      glances = 61208;
      prometheus = 9100;
    };
  };

  network = {
    subnet = "192.168.4.0";
    subnetPrefix = 22;
    gateway = "192.168.4.1";
    dns = [
      "192.168.4.1"
      "1.1.1.1"
    ];
    ssid = "MikroTik-75856A";
    tz = "America/New_York";
    adguard = "192.168.5.1";
  };
}
