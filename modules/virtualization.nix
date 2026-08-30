{ pkgs, ... }:

{
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
    daemon.settings = {
      features.cdi = true;
      log-driver = "journald";
      default-address-pools = [
        { base = "172.30.0.0/16"; size = 24; }
      ];
    };
  };

  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = false;
      swtpm.enable = true;
      ovmf = {
        enable = true;
        packages = [ pkgs.OVMFFull.fd ];
      };
    };
  };

  programs.virt-manager.enable = true;
  virtualisation.spiceUSBRedirection.enable = true;

  environment.systemPackages = with pkgs; [
    docker-compose
    dnsmasq
    spice-gtk
    virt-viewer
    virtiofsd
  ];

  # Uncomment if CUDA/AI workloads inside Docker need the RTX.
  # hardware.nvidia-container-toolkit.enable = true;
}
