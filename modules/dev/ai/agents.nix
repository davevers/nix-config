{ inputs, ... }:
{
  flake-file.inputs.jailed-agents.url = "github:andersonjoseph/jailed-agents";

  flake-file.nixConfig = {
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  den.aspects.agents = {
    nixos = { pkgs, ... }: {
      environment.systemPackages = with inputs.jailed-agents.packages.${pkgs.system}; [
        jailed-opencode2
        jailed-pi
        jailed-omp
        jailed-codex
      ];
    };

    provides.to-users = {
      hjem = { lib, ... }: {
        files =
          lib.genAttrs
            [
              ".opencode"
              ".config/opencode"
              ".local/share/opencode"
              ".local/state/opencode"
              ".cache/opencode"
              ".omp"
              ".codex"
              ".pi"
            ]
            (_: {
              type = "directory";
              permissions = "700";
            });
      };
    };
  };
}
