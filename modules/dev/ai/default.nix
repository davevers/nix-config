{ den, ... }:
{
  den.aspects.ai = {
    includes = [
      den.aspects.pi
      (den.batteries.unfree [
        "chatgpt"
        "chatgpt-primary-runtime"
      ])
    ];
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs.unstable; [
          handy
          chatgpt
          bubblewrap
          codex
          herdr-desktop
        ];
      };
  };
}
