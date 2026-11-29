{ den, ... }:
{
  den.aspects.dev = {
    includes = [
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
