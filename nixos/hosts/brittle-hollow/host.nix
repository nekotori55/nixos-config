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

      servers.server = {
        enable = true;
        package = pkgs.neoforgeServers.neoforge-26_1_2;
        restart = "no";

        jvmOpts = "-Xms2G -Xmx2G";

        symlinks = {
          "mods" = "${modpack}/mods";
          "datapacks" = "${modpack}/datapacks";
          "resourcepacks" = "${modpack}/resourcepacks";
          "shaderpacks" = "${modpack}/shaderpacks";
        };
        files = {
          "config" = "${modpack}/config";
          "configureddefaults" = "${modpack}/configureddefaults";
          "server.properties" = "${modpack}/default-server.properties";
          "kubejs" = "${modpack}/kubejs";
        };
      };
    };
}
