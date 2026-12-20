{
  den.aspects.dev = {
    nixos = { pkgs, ... }: {
      programs.neovim = {
        enable = true;
        package = pkgs.unstable.neovim-unwrapped;
        defaultEditor = true;
        viAlias = true;
        vimAlias = true;
      };
      environment.systemPackages = with pkgs; [
        tree-sitter
        gcc
      ];
    };
  };
}
