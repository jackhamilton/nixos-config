{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:
let
  astronautSakura = pkgs.sddm-astronaut.override {
    embeddedTheme = "pixel_sakura";
  };
in
{
  services.bootvine.enable = true;

  environment.systemPackages = with pkgs; [
    astronautSakura
    ghostty
  ];
  boot.loader = {
    efi.canTouchEfiVariables = true;

    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev"; # required for EFI
      useOSProber = true;
    };
  };

  # Hyprland setup
  services = {
    displayManager = {
      sessionPackages = [ pkgs.hyprland ];
      defaultSession = "hyprland";
      sddm = {
        enable = true;
        wayland.enable = true;
        theme = lib.mkForce "sddm-astronaut-theme";
        extraPackages = [ pkgs.sddm-astronaut ];
      };
    };
  };

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    systemd.setPath.enable = true;
  };
}
