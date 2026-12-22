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

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3";
    flake = "/etc/nixos/"; # sets NH_OS_FLAKE variable for you
  };

  boot.loader = {
    efi.canTouchEfiVariables = true;
    systemd-boot.enable = true;
    systemd-boot.configurationLimit = 2;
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
