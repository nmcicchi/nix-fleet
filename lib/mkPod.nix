{
  name,
  uid,
  subStart,
  subCount ? 65536,
}:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  uidStr = toString uid;
  runtimeDir = "user-runtime-dir@${uidStr}.service";

  podAppdataDir = "/appdata/podman/pods/${name}";
  podGraphRoot = "${podAppdataDir}/storage";
  podRunRoot = "/run/containers/pods/${name}";

  podStorageConf = pkgs.writeText "podman-${name}-storage.conf" ''
    [storage]
    driver = "overlay"
    graphroot = "${podGraphRoot}"
    runroot = "${podRunRoot}"
  '';

  # Every oci-container that runs as this pod's rootless user
  containers = lib.filterAttrs (
    _: c: c.podman.user == name
  ) config.virtualisation.oci-containers.containers;
in
{
  users.groups.${name} = { };
  users.users.${name} = {
    isNormalUser = true;
    inherit uid;
    group = name;
    linger = true; # keep /run/user/<uid> alive without a login session
    subUidRanges = [
      {
        startUid = subStart;
        count = subCount;
      }
    ];
    subGidRanges = [
      {
        startGid = subStart;
        count = subCount;
      }
    ];
  };

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  systemd.tmpfiles.rules = [
    "d /appdata/podman 0755 root root -"
    "d /appdata/podman/pods 0755 root root -"
    "d ${podAppdataDir} 0700 ${name} ${name} -"
    "d ${podGraphRoot} 0700 ${name} ${name} -"
    "d ${podRunRoot} 0700 ${uidStr} ${uidStr} -"
  ];

  systemd.services = lib.mapAttrs' (
    cname: _:
    lib.nameValuePair "podman-${cname}" {
      requires = [ runtimeDir ];
      after = [ runtimeDir ];
      environment = {
        XDG_RUNTIME_DIR = lib.mkDefault "/run/user/${uidStr}";
        CONTAINERS_STORAGE_CONF = lib.mkDefault "${podStorageConf}";
      };
      path = [ "/run/wrappers" ];
    }
  ) containers;
}
