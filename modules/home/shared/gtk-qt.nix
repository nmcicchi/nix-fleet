{ pkgs, ... }: {
  gtk = {
    enable = true;
    font = {
      name = "FiraCode Nerd Font";
      size = 10;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
  };

  # Adwaita as a fallback for symbolic icons Papirus lacks
  home.packages = [ pkgs.adwaita-icon-theme ];

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
    style.name = "adwaita-dark";
  };
}
