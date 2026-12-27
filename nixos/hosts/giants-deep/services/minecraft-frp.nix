{config, ...}: {
  services.frp.instances.minecraft = {
    enable = true;
    role = "server";

    environmentFiles = [
      config.age.secrets."minecraft-frp".path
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

  modules.services.agenix.secrets."minecraft-frp" = {
    file = "brittle-hollow/frp-token.age";
    mode = "400";
  };
}
