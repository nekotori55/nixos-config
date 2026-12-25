{
  pkgs,
  config,
  lib,
  ...
}:
let
  inherit (lib) ;
in
{
  services.xray = {
    enable = true;
    settingsFile = config.age.secrets."xray".path;
  };

  modules.services.agenix.secrets."xray" = {
    file = "brittle-hollow/xray.age";
    # path = "/run/agenix/xray";
    mode = "400";
  };
}
