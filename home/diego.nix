{ inputs, pkgs, ... }:

{
  imports = [
    inputs.noctalia.homeModules.default
  ];

  home = {
    username = "diego";
    homeDirectory = "/home/diego";
    stateVersion = "26.05";
  };

  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    settings.init.defaultBranch = "main";
  };

  programs.ghostty = {
    enable = true;
    settings = {
      font-family = "JetBrainsMono Nerd Font";
      font-size = 11;
      window-decoration = false;
      confirm-close-surface = false;
    };
  };

  programs.noctalia = {
    enable = true;
    systemd.enable = false;
    settings = {
      accessibility.ui_scale = 1.0;
      shell = {
        font_family = "Inter";
        time_format = "{:%H:%M}";
        date_format = "%A, %d/%m/%Y";
        telemetry_enabled = false;
        polkit_agent = true;
        settings_show_advanced = true;
      };
      theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Noctalia";
      };
      wallpaper = {
        enabled = true;
        fill_mode = "crop";
      };
      notification.enable_daemon = true;
      lockscreen.enabled = true;
      audio.enable_overdrive = false;
      nightlight = {
        enabled = false;
        temperature_day = 6500;
        temperature_night = 4000;
      };
      idle.behavior = {
        lock = {
          timeout = 600;
          action = "lock";
          enabled = true;
        };
        screen-off = {
          timeout = 660;
          action = "screen_off";
          enabled = true;
        };
      };
      bar.main = {
        position = "top";
        thickness = 34;
        background_opacity = 0.94;
        radius = 12;
        margin_ends = 12;
        margin_edge = 8;
        reserve_space = true;
        start = [ "launcher" "workspaces" ];
        center = [ "clock" ];
        end = [
          "media"
          "tray"
          "notifications"
          "network"
          "bluetooth"
          "volume"
          "brightness"
          "battery"
          "control-center"
          "session"
        ];
      };
    };
  };

  xdg.configFile."hypr/hyprland.lua".source = ./hyprland.lua;

  home.packages = with pkgs; [
    devbox
    direnv
    lazydocker
    lazygit
    bitwarden-cli
    vscode
    mise
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
