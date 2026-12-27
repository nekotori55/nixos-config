{
  config,
  inputs,
  system,
  ...
}: let
  xui = config.modules.xui.enable;
  system = config.nixpkgs.hostPlatform.system;
in {
  services.nginx = {
    virtualHosts."nekotori55.space" = {
      enableACME = true;

      listen = [
        {
          addr = "0.0.0.0";
          port = 80;
        }
        {
          addr = "0.0.0.0";
          port =
            if xui
            then 8080
            else 443;
        }
      ];

      root = inputs.nekotori55-space.packages.${system}.website;
    };
  };

  networking.firewall.allowedTCPPorts = [
    443
    80
  ];
}
