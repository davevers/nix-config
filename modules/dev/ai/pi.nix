{
  den,
  inputs,
  self,
  ...
}:
{
  flake.lib.mkJailedPi =
    { pkgs, secretPath }:
    import ../../../lib/mk-jailed-pi.nix {
      inherit pkgs secretPath;
      jail-nix = inputs.jail-nix;
    };

  den.aspects.pi = {
    nixos = { config, pkgs, ... }: {
      sops.secrets."mistral/api-key" = {
        sopsFile = self + /secrets/pi.yaml;
        owner = "dave";
        mode = "0400";
      };
      environment.systemPackages = [
        (
          (self.lib.mkJailedPi {
            inherit pkgs;
            secretPath = config.sops.secrets."mistral/api-key".path;
          })
            { }
        )
      ];
    };
    provides.to-users.hjem = { config, ... }: {
      xdg.config.files."pi".source = config.impure.dotsDir + "/pi";
    };
  };
}
