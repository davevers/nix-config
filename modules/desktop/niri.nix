{ den, inputs, ... }:
{
  den.aspects.niri = {
    nixos =
      { pkgs, ... }:
      let
        polkit-agent = pkgs.writeShellScriptBin "polkit-agent" ''
          exec ${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1
        '';
      in
      {
        # programs.niri.enable = true;
        # xdg.portal = {
        #   enable = true;
        #   wlr.enable = true;
        #   extraPortals = [
        #     pkgs.xdg-desktop-portal-gtk
        #     inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
        #   ];
        #   config.common = {
        #     default = [ "gtk" ];
        #     "org.freedesktop.impl.portal.FileChooser" = [
        #       "luciole"
        #       "gtk"
        #     ];
        #   };
        # };
        environment.systemPackages = with pkgs; [
          rose-pine-cursor
          everforest-cursors
          cliphist
          wl-clipboard
          polkit-agent
          wtype
        ];
      };

    provides.to-users = {
      hjem =
        { config, pkgs, ... }:
        {
          xdg.config.files =
            let
              dots = config.impure.dotsDir;
            in
            {
              "niri".source = dots + "/niri";
            };
        };
    };
  };
}
