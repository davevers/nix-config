{ den, ... }:
{
  den.aspects.desktop = {
    includes = with den.aspects; [
      firefox
      ghostty
      flatpak
      helium
      kitty
      niri
      noctalia
      noctalia-greeter
      proton
      obsidian
      vscodium
      umbriel
      whatsapp
      zed
    ];

    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          seahorse
          nautilus
          papirus-icon-theme
        ];

        programs.dconf = {
          enable = true;

          profiles.user.databases = [
            {
              settings."org/gnome/desktop/interface" = {
                font-name = "Adwaita Sans 11";
                monospace-font-name = "Maple Mono NF 14";
                color-scheme = "prefer-light";
                gtk-theme = "Adwaita";
              };
            }
          ];
        };

        programs.localsend.enable = true;
      };

    provides.to-users = {
      hjem = {
        files =
          let
            gtkSettings = ''
              [Settings]
              gtk-font-name=Adwaita Sans 11
              gtk-icon-theme-name=Papirus
            '';
          in
          {
            ".config/gtk-3.0/settings.ini".text = gtkSettings;
            ".config/gtk-4.0/settings.ini".text = gtkSettings;
          };
      };
    };
  };
}
