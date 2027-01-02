{ pkgs, ... }:
let
  stable = with pkgs; [
    wget
    jq
    tmux
    git
    fastfetch
    curl
    yazi
    wl-clipboard
    sops
    age
    tree
    usbutils
    iftop
    btop
    tcpdump
    tack
  ];
in
{
  environment.systemPackages = stable;
}
