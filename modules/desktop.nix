{ inputs, pkgs, ... }:

{
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  programs.uwsm.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # Noctalia v5 module from its pinned flake.
  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
    # Home Manager owns the user service and settings, avoiding two services.
    systemd.enable = false;
  };

  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --sessions /run/current-system/sw/share/wayland-sessions";
      user = "greeter";
    };
  };

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      font-awesome
      inter
      jetbrains-mono
      nerd-fonts.jetbrains-mono
      noto-fonts
      noto-fonts-color-emoji
    ];
  };

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    GTK_IM_MODULE= "simple";
  };

  environment.systemPackages = with pkgs; [
    brightnessctl
    firefox
    ghostty
    grim
    hyprpicker
    libnotify
    loupe
    nautilus
    networkmanagerapplet
    pavucontrol
    playerctl
    slurp
    swappy
    wl-clipboard
  ];
}
