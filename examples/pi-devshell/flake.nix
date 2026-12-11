{
  description = "Project packages shared with the jailed Pi command";
  inputs.nix-config.url = "git+file:///home/dave/workspace/nix-config";
  outputs =
    { nix-config, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nix-config.inputs.nixpkgs { inherit system; };
      pkgs-unstable = import nix-config.inputs.nixpkgs-unstable { inherit system; };
      projectPackages = with pkgs; [
        rustc
        cargo
        rustfmt
      ];
      pi = nix-config.lib.mkJailedPi {
        pkgs = pkgs-unstable; # pi-coding-agent tracks unstable
        secretPath = "/run/secrets/mistral/api-key";
        extraPackages = projectPackages;
      };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = projectPackages ++ [ pi ];
      };
    };
}
