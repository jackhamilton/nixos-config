{ lib, pkgs, ... }:
{
  services.seerr = {
    enable = true;
    openFirewall = true;
  };

  services.prowlarr = {
    enable = true;
    openFirewall = true;
    dataDir = "/var/lib/prowlarr";
  };

  services.radarr = {
    enable = true;
    openFirewall = true;
    dataDir = "/var/lib/radarr";
    group = "media";
  };

  services.sonarr = {
    enable = true;
    openFirewall = true;
    dataDir = "/var/lib/sonarr";
    group = "media";
  };

  services.lidarr = {
    enable = true;
    openFirewall = true;
    dataDir = "/var/lib/lidarr";
    group = "media";
  };

  services.readarr = {
    enable = true;
    openFirewall = true;
    dataDir = "/var/lib/readarr";
    group = "media";
  };

  systemd.services = {
    radarr.serviceConfig.UMask = lib.mkForce "0002";
    sonarr.serviceConfig.UMask = lib.mkForce "0002";
    lidarr.serviceConfig.UMask = lib.mkForce "0002";
    readarr.serviceConfig.UMask = lib.mkForce "0002";
  };

  services.nginx = {
    enable = true;
    virtualHosts = {
      "192.168.1.17" = {
        locations = {
          "/prowlarr/" = {
            proxyPass = "http://127.0.0.1:9696";
            recommendedProxySettings = true;
          };
        };
      };
    };
  };
}
