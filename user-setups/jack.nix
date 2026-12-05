{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:
{
  users.users.jack = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "input"
      "plugdev"
    ];
    packages = with pkgs; [
      tree
    ];
  };

  users.groups.plugdev = { };

  security.sudo.wheelNeedsPassword = false;
}
