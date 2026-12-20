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
        username_display = "displayname";
        user_gutter_width = 15;
        default_room = "#myroom:matrix.example.com";
        notifications.enabled = true;
        default_markup = "markdown";
        normal_after_send = true;
        state_event_display = true;
        read_receipt_send = true;

        image_preview = {
          size = {
            width = 66;
            height = 30;
          };
        };

        layout = {
          style = "new";
        };
      };
    };
  };
}
