{config, ...}: {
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
}
