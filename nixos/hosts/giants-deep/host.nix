{
  pkgs,
  config,
  lib,
  ...
}: {
  imports = [
    ./hardware
    ./modules.nix
    ./services
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "26.05";

  modules.xui.enable = true;
}
