{
  pkgs,
  lib,
  config,
  inputs,
  ...
}: {
  imports = [
    inputs.nix-minecraft.nixosModules.minecraft-servers
    ./frp.nix
  ];

  nixpkgs.overlays = [
    inputs.nix-minecraft.overlay
  ];

  services.minecraft-servers = let
    inherit (lib) optionals join concatLists;

    ftb-evolution-2-modpack =
      pkgs.callPackage ./ftb-modpack.nix
      {
        modpack-id = "135"; # FTB Evolution 2
        modpack-version = "v1.11.0";
        modpack-version-id = "100634"; #v1.11.0 id
        installer-hash = "sha256-z0c88MtA3HOKTeJml/88NQgfo+oM34b0Cl9UCGFt4ZY=";
        output-hash = "sha256-eZAUSCM05i7ojdWpZKIH1H6l6Q1OZgLZ783lUWUQWFg=";
      };

    motd = ''\u00a76\u00a7l[\u00a7e\u00a7lFTB Evolution 2\u00a7r v1.11.0\u00a76\u00a7l]\u00a7d \ud83e\uddea \u041c\u0430\u0433\u0438\u044f \u00a77\u0438 \u00a72\u00a7k\u041d\u0435\u041c\u0430\u0433\u0438\u044f \u2604'';

    jvm-args = {
      memory = [
        "-Xms2G"
        "-Xmx4G"
      ];
      timeout-fix = [
        "-Dfml.readTimeout=180"
        "-Dfml.loginTimeout=180"
      ];
      proxy = [
        "-DsocksProxyHost=127.0.0.1"
        "-DsocksProxyPort=10808"
      ];
    };

    construct-jvm-args = args: join " " (concatLists args);
  in {
    enable = true;
    eula = true;
    openFirewall = true;
    managementSystem.systemd-socket.enable = true;

    servers.server = {
      enable = true;
      package = pkgs.neoforgeServers.neoforge-26_1_2;
      restart = "on-failure";

      jvmOpts = construct-jvm-args (with jvm-args; [
        memory
        timeout-fix
        (optionals config.services.xray.enable proxy)
      ]);

      symlinks = {
        "mods" = "${ftb-evolution-2-modpack}/mods";
        "datapacks" = "${ftb-evolution-2-modpack}/datapacks";
        "resourcepacks" = "${ftb-evolution-2-modpack}/resourcepacks";
        "shaderpacks" = "${ftb-evolution-2-modpack}/shaderpacks";
      };
      files = {
        "config" = "${ftb-evolution-2-modpack}/config";
        "configureddefaults" = "${ftb-evolution-2-modpack}/configureddefaults";
        "kubejs" = "${ftb-evolution-2-modpack}/kubejs";
        "server-icon.png" = ./server-icon.png;
      };

      serverProperties = {
        allow-flight = "true";
        difficulty = "hard";
        motd = motd;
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
    };
  };

  users.users.${config.modules.settings.default-user.username} = {
    extraGroups = ["minecraft"];
  };
}
