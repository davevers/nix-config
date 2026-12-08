{ den, ... }:
{
  den.aspects.dev = {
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
        environment.systemPackages = with pkgs; [
          handy
          chatgpt
        ];
      };
  };
}
