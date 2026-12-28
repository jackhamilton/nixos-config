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
        {
          home-manager.sharedModules = [
            ({ lib, ... }: {
              # The pinned home-config still imports the chezmoi activation module.
              disabledModules = [ "${home-config}/repos.nix" ];
              options.home.packages = lib.mkOption {
                apply = builtins.filter (pkg: lib.getName pkg != "chezmoi");
              };
            })
          ];
        }
        agenix.nixosModules.default
      ];
      nixAdditionalCore = [
        # superceded by nh?
        # ./nix/garbage-collection.nix
        ./user-setups/jack.nix
        ./networking/ssh.nix
        ./networking/linux-personal.nix
        ./host-specific/linux-personal.nix
        ./nix/lix.nix
        ./boot.nix
        ./console/console.nix
        ./services.nix
        ./services/firmware-updates.nix
        ./audio.nix
        ./theme/theme.nix
        ./nix/home-manager-program.nix
        bootvine.nixosModules.default
        catppuccin.nixosModules.catppuccin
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
            media_mount_subfolder = "";
            home_dir = "/home/jack";
            uid = "1000";
            gid = "100";
          }; # lets modules access inputs if needed
          modules = [
            ./hardware/desktop.nix
            ./host-specific/desktop-printer.nix
            ./networking/cloud.nix
            ./programs/kdeconnect.nix
            ./networking/ssh-client-key.nix
            ./host-specific/graphics-drivers.nix
            {
              environment.systemPackages = [ agenix.packages.${system}.default ];
            }
            {
              nixpkgs.overlays = [ nixgl.overlay ];
            }
          ]
          ++ coreModules nixpkgs "desktop"
          ++ nixAdditionalCore;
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
          ++ nixAdditionalCore;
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
            media_mount_subfolder = "seafile";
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
            media_mount_subfolder = "";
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
            media_mount_subfolder = "";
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
