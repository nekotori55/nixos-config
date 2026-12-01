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
      modpack = { };

      mcVer = modpack.manifest.versions.minecraft;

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
        package = pkgs.fabricServers.fabric-1_18_2;
      };
    };

  environment.systemPackages = with pkgs; [
    tmux
  ];
}
