{ inputs, ... }:
{
  flake-file.inputs.umbriel.url = "github:noctalia-dev/umbriel/cachix";

  flake-file.nixConfig = {
    extra-substituters = [ "https://umbriel.cachix.org" ];
    extra-trusted-public-keys = [
      "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
    ];
  };

  den.aspects.umbriel = {
    nixos = {
      imports = [ inputs.umbriel.nixosModules.default ];
      programs.umbriel.enable = true;
      xdg.portal.config.umbriel."org.freedesktop.impl.portal.FileChooser" = [
        "luciole"
        "gtk"
      ];
    };

    provides.to-users = {
      hjem =
        { config, ... }:
        {
          xdg.config.files."umbriel".source = config.impure.dotsDir + "/umbriel";
        };
    };
  };
}
