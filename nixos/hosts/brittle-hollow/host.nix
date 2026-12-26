{
  pkgs,
  config,
  lib,
  inputs,
  ...
}:
let
  inherit (builtins) concatLists;
  inherit (lib) optionals;
  join = builtins.concatStringsSep;

in
{
  imports = [
    ./hardware
    ./modules.nix
    inputs.nix-minecraft.nixosModules.minecraft-servers

    ./proxy.nix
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
        # tmux.enable = true;
        systemd-socket.enable = true;
      };

      servers.server =
        let
          custom-motd = ''\u00a76\u00a7l[\u00a7e\u00a7lFTB Evolution 2\u00a7r v1.11.0\u00a76\u00a7l]\u00a7d \ud83e\uddea \u041c\u0430\u0433\u0438\u044f \u00a77\u0438 \u00a72\u00a7k\u041d\u0435\u041c\u0430\u0433\u0438\u044f \u2604'';

          jvm-args = [
            "-Xms2G"
            "-Xmx4G"
            "-Dfml.readTimeout=180"
            "-Dfml.loginTimeout=180"
          ];

          proxy-jvmargs = [
            "-DsocksProxyHost=127.0.0.1"
            "-DsocksProxyPort=10808"
          ];

        in
        rec {
          enable = true;
          package = pkgs.neoforgeServers.neoforge-26_1_2;
          restart = "on-failure";

          jvmOpts = join " " (concatLists [
            jvm-args
            (optionals config.services.xray.enable proxy-jvmargs)
          ]);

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
            "server-icon.png" = ./server-icon.png;
          };

          serverProperties = {
            allow-flight = "true";
            difficulty = "hard";
            motd = custom-motd;
            simulation-distance = 10;
            view-distance = 10;
            white-list = true;
            max-players = 5;
            enable-command-block = true;
            sync-chunk-writes = false;
            max-tick-time = 180000;
            spawn-protection = 0;
            read-timeout = 120;
          };

          whitelist = {
            "kefrnik" = "cf01d3a8-4e2d-42eb-af56-71aafc11561b";
            "W1eEz" = "b4b1e877-4a01-4f89-908a-8a8c34407865";
            "LolikOF" = "b0585929-5785-475d-aae3-66b018868a9e";
            "CoolichWithYou" = "8ae23224-9821-4985-a9fc-b2981e0be784";
          }
          // operators;

          operators = {
            # "kefrnik" = "cf01d3a8-4e2d-42eb-af56-71aafc11561b";
          };

        };
    };

  services.frp.instances.minecraft = {
    enable = true;
    role = "client";

    environmentFiles = [
      config.age.secrets."frp-token".path
    ];

    settings = {
      serverAddr = "nekotori55.space";
      serverPort = 7000;

      auth = {
        method = "token";
        token = "{{ .Envs.FRPTOKEN }}";
      };

      proxies = [
        {
          name = "minecraft-java";
          type = "tcp";
          localIP = "127.0.0.1";
          localPort = 25565;
          remotePort = 25565;
        }
      ];
    };
  };

  modules.services.agenix.secrets."frp-token" = {
    file = "brittle-hollow/frp-token.age";
    mode = "400";
  };

  users.users.${config.modules.settings.default-user.username} = {
    extraGroups = [ "minecraft" ];
  };
}
