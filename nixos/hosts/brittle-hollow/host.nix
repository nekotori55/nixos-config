{
  pkgs,
  config,
  lib,
  inputs,
  ...
}:
{
  imports = [
    ./hardware
    ./modules.nix
    inputs.nix-minecraft.nixosModules.minecraft-servers
  ];

  nixpkgs.overlays = [
    inputs.nix-minecraft.overlay
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "26.05";

  services.minecraft-servers =
    let
      modpack = (pkgs.callPackage ./modpack.nix { });
    in
    {
      enable = true;
      eula = true;
      openFirewall = true;

      managementSystem = {
        tmux.enable = false;
        systemd-socket.enable = true;
      };

      servers.server = rec {
        enable = true;
        package = pkgs.neoforgeServers.neoforge-26_1_2;
        restart = "no";

        jvmOpts = "-Xms2G -Xmx4G";

        symlinks = {
          "mods" = "${modpack}/mods";
          "datapacks" = "${modpack}/datapacks";
          "resourcepacks" = "${modpack}/resourcepacks";
          "shaderpacks" = "${modpack}/shaderpacks";
        };
        files = {
          "config" = "${modpack}/config";
          "configureddefaults" = "${modpack}/configureddefaults";
          # "server.properties" = "${modpack}/default-server.properties";
          "kubejs" = "${modpack}/kubejs";
        };

        serverProperties = {
          allow-flight = "true";
          difficulty = "hard";
          motd = "nekotori55's personal minecraft server!";
          simulation-distance = 10;
          view-distance = 10;
          white-list = true;
          max-players = 3;
          enable-command-block = true;
          sync-chunk-writes = false;
          max-tick-time = 180000;
          spawn-protection = 0;
        };

        whitelist = {
        }
        // operators;

        operators = {
          "kefrnik" = "cf01d3a8-4e2d-42eb-af56-71aafc11561b";
        };

      };
    };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;

    settings = {
      publish = {
        publish-addresses = true;
        disable-publishing = false;
        # publish-workstation = true;
      };
    };
  };
}
