{
  description = "NixOS configuration (flake)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-older.url = "github:NixOS/nixpkgs/nixos-25.05";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    home-config.url = "github:jackhamilton/home-manager/main";
    home-config.inputs.nixpkgs.follows = "nixpkgs";
    home-config.inputs.home-manager.follows = "home-manager";
    catppuccin.url = "github:catppuccin/nix";
    agenix.url = "github:ryantm/agenix";
    bootvine = {
      url = "git+https://codeberg.org/wvhulle/bootvine";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    clipboard-sync.url = "github:dnut/clipboard-sync";
    nixgl.url = "github:guibou/nixGL";
  };
  outputs =
    {
      nixpkgs,
      nixpkgs-unstable,
      nixpkgs-older,
      home-manager,
      home-config,
      agenix,
      bootvine,
      catppuccin,
      clipboard-sync,
      nixgl,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      coreModules = nixpkgsInput: hmProfile: [
        { nix.registry.nixpkgs.flake = nixpkgsInput; }
        ./configuration.nix
        ./console/fish.nix
        home-manager.nixosModules.home-manager
        home-config.nixosModules.${hmProfile}
        agenix.nixosModules.default
      ];
      desktopAdditionalCore = [
        ./nix/garbage-collection.nix
        ./networking/ssh.nix
        ./nix/lix.nix
        bootvine.nixosModules.default
        ./boot.nix
        ./console/console.nix
        ./services.nix
        ./services/firmware-updates.nix
        ./user-setups/jack.nix
        ./networking/desktop.nix
        ./host-specific/desktop.nix
        ./audio.nix
        ./host-specific/graphics-drivers.nix
        ./theme/theme.nix
        catppuccin.nixosModules.catppuccin
        clipboard-sync.nixosModules.default
      ];
      serverAdditionalCore = [
        ./networking/server.nix
        ./server-setups/server.nix
      ];
    in
    {
      nixosConfigurations = {
        desktop = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs;
            inherit system;
            hostname = "nixos-desktop";
            media_mountpoint = "";
            home_dir = "/home/jack";
            uid = "1000";
            gid = "1000";
          }; # lets modules access inputs if needed
          modules = [
            ./hardware/desktop.nix
            ./networking/cloud.nix
            ./programs/kdeconnect.nix
            ./networking/ssh-client-key.nix
            {
              environment.systemPackages = [ agenix.packages.${system}.default ];
            }
            {
              nixpkgs.overlays = [ nixgl.overlay ];
            }
          ]
          ++ coreModules nixpkgs "desktop"
          ++ desktopAdditionalCore;
        };
        # MARK: Laptop configuration
        laptop = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs;
            inherit system;
            hostname = "nixos-laptop";
          }; # lets modules access inputs if needed
          modules = [
            ./hardware/laptop.nix
            ./host-specific/laptop.nix
            ./networking/ssh-client-key.nix
            {
              environment.systemPackages = [ agenix.packages.${system}.default ];
            }
          ]
          ++ coreModules nixpkgs "laptop"
          ++ desktopAdditionalCore;
        };

        # MARK: Seafile server
        seafile = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs;
            hostname = "seafile";
            ip_address = "192.168.1.13";
            allowedTCPPorts = [
              8000
              8082
              8080
              80
              443
            ];
            allowedUDPPorts = [
              8000
              8082
              8080
              80
              443
            ];
            media_mountpoint = "seafile";
            home_dir = "/home/seafile";
            uid = "seafile";
            gid = "seafile";
          };
          modules = [
            (
              { ... }@moduleArgs:
              (import "${nixpkgs-older}/nixos/modules/services/networking/seafile.nix") (
                moduleArgs
                // {
                  pkgs = nixpkgs-older.legacyPackages.${system};
                }
              )
            )
            ./hardware/seafile.nix
            ./server-setups/server-programs/seafile-program.nix
            ./networking/cloud.nix
            ./networking/wireguard.nix
          ]
          ++ coreModules nixpkgs "server"
          ++ serverAdditionalCore;
        };

        # MARK: Qbittorrent server
        qbittorrent = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs;
            hostname = "qBittorrent";
            ip_address = "192.168.1.19";
            media_mountpoint = "";
            home_dir = "/home/qbittorrent";
            uid = "1000";
            gid = "1000";
            allowedUDPPorts = [
              8080
              80
              443
              9911
            ];
            allowedTCPPorts = [
              8080
              80
              443
              9911
            ];
          };
          modules = [
            ./hardware/qbittorrent.nix
            ./server-setups/server-programs/qbittorrent.nix
            ./networking/wireguard.nix
            ./networking/cloud.nix
          ]
          ++ coreModules nixpkgs "server"
          ++ serverAdditionalCore;
        };

        # MARK: Radicale server
        radicale = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs;
            hostname = "radicale";
            ip_address = "192.168.1.12";
            allowedUDPPorts = [
              8080
              80
              443
              5232
            ];
            allowedTCPPorts = [
              8080
              80
              443
              5232
            ];
          };
          modules = [
            ./hardware/radicale.nix
            ./server-setups/server-programs/radicale.nix
          ]
          ++ coreModules nixpkgs "server"
          ++ serverAdditionalCore;
        };

        # MARK: Template server
        nginx = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs;
            hostname = "nginx";
            ip_address = "192.168.1.15";
            allowedUDPPorts = [
              80
              443
            ];
            allowedTCPPorts = [
              80
              443
            ];
          };
          modules = [
            ./hardware/nginx.nix
            ./server-setups/server-programs/nginx.nix
          ]
          ++ coreModules nixpkgs "server"
          ++ serverAdditionalCore;
        };

        # MARK: Template server
        arrsuite = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs;
            hostname = "servarr";
            ip_address = "192.168.1.17";
            uid = "1000";
            gid = "media";
            media_mountpoint = "";
            home_dir = "/home/radarr";
            allowedUDPPorts = [ ];
            allowedTCPPorts = [ ];
          };
          modules = [
            ./hardware/arrsuite.nix
            ./server-setups/arrsuite-config.nix
            ./server-setups/server-programs/arrsuite.nix
            ./user-setups/arr-users.nix
            ./networking/cloud.nix
          ]
          ++ coreModules nixpkgs "server"
          ++ serverAdditionalCore;
        };

        # MARK: Template server
        template = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs;
            hostname = "template";
            ip_address = "192.168.1.99";
            allowedUDPPorts = [ ];
            allowedTCPPorts = [ ];
          };
          modules = [
            ./hardware/template.nix
          ]
          ++ coreModules nixpkgs "server"
          ++ serverAdditionalCore;
        };
      };
    };
}
