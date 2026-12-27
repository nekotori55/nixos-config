{
  config,
  lib,
  ...
}: let
  inherit (lib) mkEnableOption;
in {
  options.modules.xui = {
    enable = mkEnableOption "3xui";
    setup-mode = mkEnableOption "open ports for inital setup";
  };

  config = lib.mkIf config.modules.xui.enable {
    virtualisation.oci-containers = {
      backend = "docker";
      containers = {
        x-ui = {
          image = "ghcr.io/mhsanaei/3x-ui:latest";
          capabilities = {
            NET_ADMIN = true;
            NET_RAW = true;
          };
          volumes = [
            "/srv/xui/db/:/etc/x-ui/"
            "/var/lib/acme/nekotori55.space/:/etc/certs"
          ];
          environment = {
            XRAY_VMESS_AEAD_FORCED = "false";
            XUI_ENABLE_FAIL2BAN = "true";
          };
          extraOptions = ["--network=host"];
        };
      };
    };

    services.nginx.virtualHosts."nekotori55.space" = {
      # to make ts work first somehow login to panel
      # and set URI PATH, SAVE (!!!IMPORTANT), RELOAD (!!!IMPORTANT)
      # then reapply the config if needed
      locations = {
        "/notapanel/" = {
          proxyWebsockets = true;
          extraConfig = ''
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection "upgrade";

            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
            proxy_set_header Host $host;
            proxy_set_header X-Forwarded-Host $http_host;
            proxy_set_header X-Forwarded-Port $server_port;

            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header Range $http_range;
            proxy_set_header If-Range $http_if_range;

            proxy_redirect off;
            proxy_pass http://127.0.0.1:2053;
          '';
        };
      };
    };

    networking.firewall.allowedTCPPorts =
      [
        2096
      ]
      ++ lib.optionals config.modules.xui.setup-mode [2053];
  };
}
# to make it work:
# get to panel settings
# setup inbound with fallback
# use no certs
# set uri path
