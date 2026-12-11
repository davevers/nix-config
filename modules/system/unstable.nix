{ den, inputs, ... }:
{
  den.aspects.unstable-packages.os.nixpkgs.overlays = [
    (final: _prev: {
      unstable = import inputs.nixpkgs-unstable {
        inherit (final.stdenv.hostPlatform) system;
        inherit (final) config;
      };
    })
  ];

  den.schema.host.includes = [ den.aspects.unstable-packages ];
}
