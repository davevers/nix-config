{ den, inputs, ... }:
{
  den.hosts.x86_64-linux.loki.users.dave = {
  };

  den.aspects.loki-firmware = {
    includes = [
      (den.batteries.unfree [
        "broadcom-bt-firmware"
        "b43-firmware"
        "xone-dongle-firmware"
        "facetimehd-calibration"
        "facetimehd-firmware"
      ])
    ];
    nixos = {
      hardware.enableAllFirmware = true;
    };
  };

  # host aspect
  den.aspects.loki = {
    includes = [
      den.aspects.pi
      den.aspects.loki-firmware
      den.aspects.workstation
      den.aspects.umbriel
    ];

    # host NixOS configuration
    nixos = {
      # Preserve the existing compatibility baseline; do not track nixpkgs.
      system.stateVersion = "25.11";

      boot = {
        loader = {
          systemd-boot.enable = true;
          efi.canTouchEfiVariables = true;
          systemd-boot.configurationLimit = 10;
        };
        plymouth.enable = true;
        extraModprobeConfig = ''
          options snd-hda-intel dmic_detect=0
          options snd-intel-dspcfg dsp_driver=1
        '';
        initrd.luks.devices."luks-4d3dca95-cccf-48da-b970-cae48ccecfd9".device =
          "/dev/disk/by-uuid/4d3dca95-cccf-48da-b970-cae48ccecfd9";
      };

      services.pipewire.wireplumber.extraConfig."51-pebble-x-volume" = {
        "monitor.alsa.rules" = [
          {
            matches = [
              {
                "device.vendor.id" = "0x041e";
                "device.product.id" = "0x3299";
              }
            ];
            actions.update-props."api.alsa.ignore-dB" = true;
          }
        ];
      };
    };
  };
}
