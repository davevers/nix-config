{ inputs, ... }:
{
  flake-file.inputs = {
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    luciole.url = "github:noctalia-dev/luciole";
    wallpkgs.url = "github:NotAShelf/wallpkgs";
  };

  flake-file.nixConfig = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  den.aspects.noctalia = {
    nixos =
      { config, pkgs, ... }:
      {
        imports = [ inputs.luciole.nixosModules.default ];
        environment.systemPackages = [
          inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
        programs.luciole.enable = true;
        xdg.portal.extraPortals = [ config.programs.luciole.package ];
        services.gvfs.enable = true;
      };

    provides.to-users = {
      hjem = {
        files = {
          "Pictures/wallpapers/everforest".source = inputs.wallpkgs + "/wallpapers/everforest";
        };
        xdg.config.files = {
          "noctalia/palettes/evergarden.json".source = ./evergarden.json;
        };
      };
    };
  };
}
