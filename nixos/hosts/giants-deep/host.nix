{
  pkgs,
  config,
  lib,
  ...
}:
{
  imports = [
    ./hardware
    ./modules.nix
    ./services
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "26.05";

  services.frp.instances.minecraft = {
    enable = true;
    role = "server";

    environmentFiles = [
      config.age.secrets."brittle-hollow/minecraft".path
    ];

    settings = {
      bindPort = 7000;

      auth.method = "token";
      auth.token = "{{ .Envs.FRPTOKEN }}";

      allowPorts = [
        {
          start = 25565;
          end = 25565;
        }
      ];
    };
  };

  networking.firewall.allowedTCPPorts = [
    7000
    25565
  ];

  modules.services.agenix.secrets."minecraft" = {
    file = "minecraft.age";
    mode = "400";
  };
}
