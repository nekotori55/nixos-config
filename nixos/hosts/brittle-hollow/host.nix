{inputs, ...}: {
  imports = [
    ./hardware

    ./modules.nix
    ./proxy.nix
    ./minecraft/server.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "26.05";
}
