{
  den,
  inputs,
  self,
  ...
}:
{
  flake.lib.mkJailedPi =
    args: import ../../../lib/mk-jailed-pi.nix (args // { jail-nix = inputs.jail-nix; });

  den.aspects.pi = {
    nixos = { config, pkgs, ... }: {
      sops.secrets."mistral/api-key" = {
        owner = "dave";
        mode = "0400";
      };
      environment.systemPackages = [
        (self.lib.mkJailedPi {
          pkgs = pkgs.unstable;
          secretPath = config.sops.secrets."mistral/api-key".path;
        })
      ];
    };
  };
}
