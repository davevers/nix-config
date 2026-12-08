{
  description = "Project packages shared with the jailed Pi command";
  inputs.nix-config.url = "path:/home/dave/workspace/nix-config";
  outputs =
    { nix-config, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nix-config.inputs.nixpkgs { inherit system; };
      projectPackages = with pkgs; [
        rustc
        cargo
        rustfmt
      ];
      pi =
        (nix-config.lib.mkJailedPi {
          inherit pkgs;
          secretPath = "/run/secrets/mistral/api-key";
        })
          { extraPackages = projectPackages; };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = projectPackages ++ [ pi ];
      };
    };
}
