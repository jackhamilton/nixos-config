{
  config,
  lib,
  pkgs,
  ...
}:
let
  clientKeys = import ../networking/authorized-client-keys.nix;
  userPasswordHash = config.age.secrets.arr-user-password-hash.path;
  mediaServiceUsers = [
    "radarr"
    "sonarr"
    "lidarr"
    "readarr"
  ];
in
{
  users.mutableUsers = false;
  users.groups.media = { };
  age.secrets.arr-user-password-hash = {
    file = ../secrets/arr-user-password-hash.age;
    mode = "0400";
  };
  users.users =
    (lib.genAttrs mediaServiceUsers (name: {
      isNormalUser = true;
      home = "/home/${name}/";
      description = name;
      extraGroups = [ "media" ];
      shell = "${pkgs.shadow}/bin/nologin";
    }))
    // {
      root = {
        hashedPasswordFile = userPasswordHash;
      };
      jack = {
        isNormalUser = true;
        home = "/home/jack/";
        description = "Jack";
        extraGroups = [ "wheel" ];
        openssh.authorizedKeys.keys = clientKeys;
        hashedPasswordFile = userPasswordHash;
      };
    };
}
