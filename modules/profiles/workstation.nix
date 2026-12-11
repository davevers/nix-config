{
  den,
  ...
}:
{
  den.aspects.workstation = {
    includes = with den.aspects; [
      base
      ai
      audio
      desktop
      dev
      fonts
      networking
      power
      printing
      shell
      sops
      tailscale
      xdg-user-dirs
    ];

    nixos = {
      users.mutableUsers = true;
      services.udisks2.enable = true;
      services.gvfs.enable = true;
      security.polkit.enable = true;
    };
  };
}
