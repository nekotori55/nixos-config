{
  config,
  ...
}:
{
  services.xray = {
    enable = true;
    settingsFile = config.age.secrets."xray".path;
  };

  modules.services.agenix.secrets."xray" = {
    file = "brittle-hollow/xray.age";
    mode = "400";
  };
}
