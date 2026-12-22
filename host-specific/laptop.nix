{ config, lib, ... }:
{
  services.power-profiles-daemon.enable = true;
  services.fprintd.enable = true;

  # SDDM's Weston greeter and the virtual console both read this keymap.
  services.xserver.xkb = {
    layout = "us";
    variant = "colemak_dh";
  };

  # Fcitx uses the XKB layout name here and an input method ID for each item.
  home-manager.users.jack.i18n.inputMethod.fcitx5.settings.inputMethod."Groups/0"."Default Layout" =
    lib.mkForce "${config.services.xserver.xkb.layout}-${config.services.xserver.xkb.variant}";
}
