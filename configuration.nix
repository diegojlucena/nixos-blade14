{ inputs, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./modules/hardware.nix
    ./modules/desktop.nix
    ./modules/virtualization.nix
  ];

  networking.hostName = "blade14";
  networking.networkmanager.enable = true;

  time.timeZone = "America/Sao_Paulo";
  i18n.defaultLocale = "pt_BR.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pt_BR.UTF-8";
    LC_IDENTIFICATION = "pt_BR.UTF-8";
    LC_MEASUREMENT = "pt_BR.UTF-8";
    LC_MONETARY = "pt_BR.UTF-8";
    LC_NAME = "pt_BR.UTF-8";
    LC_NUMERIC = "pt_BR.UTF-8";
    LC_PAPER = "pt_BR.UTF-8";
    LC_TELEPHONE = "pt_BR.UTF-8";
    LC_TIME = "pt_BR.UTF-8";
  };
  # US International with dead keys. In the graphical session, apostrophe
  # followed by c produces ç; AltGr+comma is an alternative shortcut.
  services.xserver.xkb = {
    layout = "us";
    variant = "intl";
  };
  console.useXkbConfig = true;

  users.users.diego = {
    isNormalUser = true;
    description = "Diego";
    extraGroups = [
      "audio"
      "docker"
      "input"
      "kvm"
      "libvirtd"
      "networkmanager"
      "video"
      "wheel"
    ];
    shell = pkgs.fish;
  };
  programs.fish.enable = true;


  security.polkit.enable = true;
  security.rtkit.enable = true;

  programs.localsend = {
    enable = true;
    openFirewall = true;
  };


  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = false;
  };

  services.fwupd.enable = true;
  services.fstrim.enable = true;
  services.thermald.enable = false; # AMD laptop; power-profiles-daemon handles profiles.

  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
      trusted-users = [ "root" "diego" ];
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
  };

  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    btop
    curl
    fd
    file
    git
    htop
    jq
    pciutils
    ripgrep
    smartmontools
    usbutils
    vim
    wget
    neovim
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup";
    extraSpecialArgs = { inherit inputs; };
    users.diego = import ./home/diego.nix;
  };

  # Keep this at the release used for the first installation.
  system.stateVersion = "26.05";
}
