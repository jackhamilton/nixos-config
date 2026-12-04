{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:
let
  astronautThemes = [
    "astronaut"
    "black_hole"
    "cyberpunk"
    "hyprland_kath"
    "jake_the_dog"
    "japanese_aesthetic"
    "pixel_sakura"
    "pixel_sakura_static"
    "post-apocalyptic_hacker"
    "purple_leaves"
  ];
  astronautTheme = builtins.elemAt astronautThemes (
    builtins.sub builtins.currentTime (
      builtins.mul
        (builtins.div builtins.currentTime (builtins.length astronautThemes))
        (builtins.length astronautThemes)
    )
  );
  sddmAstronaut = pkgs.sddm-astronaut.override {
    embeddedTheme = astronautTheme;
  };
in
{
  services.bootvine.enable = true;

  environment.systemPackages = with pkgs; [
    sddmAstronaut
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
