{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    # nixgl.nixGLIntel
    pkgs.qmk-udev-rules
  ];

  # The pinned home-config still declares this bridge. Linux passkeys use the browser extension.
  home-manager.users.jack.home.file.".config/discord/NativeMessagingHosts/com.8bit.bitwarden.json".enable =
    false;

  programs.steam.enable = true;
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  services.flatpak.enable = true;
  services.ratbagd.enable = true;

  services.swapspace.enable = true;

  services.udev.packages = [
    pkgs.qmk-udev-rules
  ];

  hardware.graphics.enable = true; # Before 24.11: hardware.opengl.driSupport
  # For 32 bit applications
  hardware.graphics.enable32Bit = true; # Before 24.11: hardware.opengl.driSupport32Bit
  hardware.graphics.extraPackages = with pkgs; [
    rocmPackages.clr
  ];

  systemd.services.flatpak-repo = {
    wantedBy = [ "multi-user.target" ];
    path = [ pkgs.flatpak ];
    script = ''
      flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
    '';
  };
}
