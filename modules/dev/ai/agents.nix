{
  den.aspects.dev = {
    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        environment.systemPackages =
          with pkgs;
          [
            codex
            bubblewrap
          ]
          ++ lib.optionals (config.networking.hostName != "loki") [ pi-coding-agent ];
      };
  };
}
