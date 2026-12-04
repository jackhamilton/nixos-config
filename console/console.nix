{
  config,
  lib,
  pkgs,
  modulesPath,
  system,
  agenix,
  ...
}:
{
  environment.systemPackages = [
    pkgs.xkeyboard-config
  ];
  systemd.tmpfiles.rules = [
    "L+ /usr/share/X11/xkb - - - - /run/current-system/sw/share/X11/xkb"
  ];

  # Select internationalisation properties.
  i18n = {
    inputMethod = {
      enable = true;
      type = "fcitx5";
    };
    defaultLocale = "en_US.UTF-8";
  };

  console = {
    font = "Lat2-Terminus16";
    useXkbConfig = true;
  };
}
