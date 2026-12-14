_: {
  programs.iamb = {
    enable = true;
    settings = {
      default_profile = "home";

      profiles.home = {
        user_id = "@nic:matrix.home";
        url = "https://matrix.home";
      };

      settings = {
        notifications.enabled = true;
        default_markup = "markdown";
        normal_after_send = true;
        state_event_display = true;
        read_receipt_send = true;
      };
    };
  };
}
