{ pkgs, lib, ... }:
{
  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = true;

    # Optional: set specific Sunshine config keys declaratively
    settings = {
      # encoder = "amdvaapi"; # or "auto" / "nvenc"
    };

    # Optional: define apps declaratively instead of only via the web UI (https://localhost:47990)
    applications = {
      env = {
        PATH = "/run/current-system/sw/bin";
      };
      apps = [
        {
          name = "Dummy Display Desktop";
          prep-cmd = [
            {
              do = "${pkgs.niri}/bin/niri msg output DP-3 on";
              undo = "${pkgs.niri}/bin/niri msg output DP-3 off";
            }
          ];
          # Leave `cmd` empty/omitted to stream the active desktop on DP-3,
          # or set e.g. ["steam" "steam://open/bigpicture"]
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
