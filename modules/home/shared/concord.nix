{
  pkgs,
  lib,
  config,
  inputs,
  term,
  ...
}:
let
  unwrappedPkg = pkgs.unstable.concord-tui;
  wrappedPkg = pkgs.symlinkJoin {
    name = "concord-tui-wrapped";
    paths = [ unwrappedPkg ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram "$out/bin/concord" \
        --run 'export CONCORD_TOKEN="$(cat ${lib.escapeShellArg config.sops.secrets.discord_token.path})"'
    '';
  };
in
{
  imports = [
    "${inputs.home-manager-unstable}/modules/programs/concord.nix"
  ];

  sops.secrets.discord_token = { };

  programs.concord = {
    enable = true;
    package = wrappedPkg;
    settings = {
      display = {
        image_protocol = "auto";
        disable_image_preview = false;
        show_avatars = true;
        show_images = true;
        media_playback = false;
        image_preview_quality = "balanced";
        attachment_viewer_quality = "original";
        animate_previews = "always";
        show_custom_emoji = true;
        circular_avatars = false;
        hour_format_24 = true;
      };
      composer.emojis_as_links = false;
      safety.enabled = true;
      presence.share_rich_presence = true;
      credentials.store = "auto";
      notifications.desktop_notifications = true;
      voice = {
        self_mute = false;
        self_deaf = false;
        allow_microphone_transmit = false;
        push_to_talk = false;
        push_to_talk_shortcut = "F8";
        noise_suppression = true;
        microphone_sensitivity = -30;
        microphone_volume = 100;
        voice_output_volume = 100;
      };
    };
  };

  xdg.desktopEntries.concord = {
    name = "Concord";
    genericName = "Discord TUI Client";
    comment = "Terminal user interface client for Discord";
    #exec = "${wrappedPkg}/bin/concord";
    exec = "${term} concord";
    terminal = true;
    categories = [
      "Network"
      "InstantMessaging"
      "Chat"
    ];
    settings = {
      Keywords = "discord;chat;tui;messaging;";
      StartupNotify = "false";
    };
  };
}
