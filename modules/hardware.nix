{ config, lib, pkgs, ... }:

let
  # Run `lspci -D -d ::03xx` in the NixOS live environment and replace both
  # nulls. See README.md for the hexadecimal-to-decimal conversion.
  amdgpuBusId = "PCI:101@0:0:0"; # Example only: "PCI:101@0:0:0"
  nvidiaBusId = "PCI:1@0:0:0"; # Example only: "PCI:1@0:0:0"
  primeConfigured = amdgpuBusId != null && nvidiaBusId != null;
in
{
  assertions = [
    {
      assertion = primeConfigured;
      message = ''
        Set amdgpuBusId and nvidiaBusId at the top of modules/hardware.nix.
        Collect the real addresses with: lspci -D -d ::03xx
      '';
    }
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages;
    kernelParams = [
      "amd_pstate=active"
      "nvidia_drm.modeset=1"
      # Prevent the Samsung NVMe controller/link from entering the PCIe power
      # states that can make this model disappear under Linux.
      "pcie_aspm=off"
      "pcie_port_pm=off"
      "nvme_core.default_ps_max_latency_us=0"
    ];
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
      timeout = 5;
    };
  };

  hardware = {
    enableRedistributableFirmware = true;
    cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    graphics = {
      enable = true;
      enable32Bit = true;
    };

    nvidia = {
      modesetting.enable = true;
      powerManagement.enable = true;
      powerManagement.finegrained = true;
      open = true;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;

      prime = lib.mkIf primeConfigured {
        offload = {
          enable = true;
          enableOffloadCmd = true;
        };
        inherit amdgpuBusId nvidiaBusId;
      };
    };

    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
  };

  services.xserver.videoDrivers = [ "amdgpu" "nvidia" ];
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.hardware.bolt.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  # Conservative default for 64 GiB RAM: no hibernation dependency and less
  # write pressure on the SSD. zram is enough for transient memory pressure.
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 25;
  };
}
