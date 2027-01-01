{
  den.aspects.dev = {
    nixos = { pkgs, ... }: {
      programs.neovim = {
        enable = true;
        # The NixOS wrapper still expects the pre-0.13 desktop filename.
        package = pkgs.symlinkJoin {
          name = "neovim-unwrapped-${pkgs.unstable.neovim-unwrapped.version}";
          paths = [ pkgs.unstable.neovim-unwrapped ];
          inherit (pkgs.unstable.neovim-unwrapped) lua meta version;
          postBuild = ''
            mv "$out/share/applications/org.neovim.nvim.desktop" "$out/share/applications/nvim.desktop"
          '';
        };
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
