{ pkgs, lib, ... }:
let
  dummyPort = "DP-3";
  mainPort = "HDMI-A-1";

  niriOutputCmd =
    action:
    pkgs.writeShellScript "sunshine-niri-${action}" ''
      set -euo pipefail
      export XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
      if [ -z "''${NIRI_SOCKET:-}" ]; then
        sock=$(ls -t "$XDG_RUNTIME_DIR"/niri.*.sock 2>/dev/null | head -n1 || true)
        [ -n "$sock" ] && export NIRI_SOCKET="$sock"
      fi
      ${pkgs.niri}/bin/niri msg output "${dummyPort}" ${action}
    '';
in
{
  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = true;

    settings = {
      # encoder = "amdvaapi"; # or "auto" / "nvenc"
      # output_name = "DP-3"; # set once confirmed by your nixpkgs Sunshine build
    };

    applications = {
      env = {
        PATH = "/run/current-system/sw/bin";
      };
      apps = [
        {
          name = "Dummy Display Desktop";
          prep-cmd = [
            {
              do = "${niriOutputCmd "on"}";
              undo = "${niriOutputCmd "off"}";
            }
          ];
          detached = [ ];
        }
      ];
    };
  };

  hardware.uinput.enable = true;

  # Allow Sunshine to emulate mouse, keyboard, and gamepad inputs
  users.users.nic.extraGroups = [
    "uinput"
    "input"
  ];

  # Optional: Required only if you plan to pass through DualShock/DualSense controllers
  services.udev.extraRules = ''
    KERNEL=="uhid", GROUP="input", MODE="0660", OPTIONS+="static_node=uhid", TAG+="uaccess"
  '';

  # enables wake on lan, must be enabled in bios
  networking.interfaces.eno1.wakeOnLan.enable = true;

  # Optional: If streaming over Tailscale, trust the interface so Tailscale traffic isn't blocked
  networking.firewall.trustedInterfaces = [ "tailscale0" ];
}
