{
  config,
  lib,
  modulesPath,
  ...
}:
{
  virtualisation.vmVariant = {

    virtualisation = {
      memorySize = 1024 * 3;
      cores = 2;

      forwardPorts = [
        # forward local port 2222 -> 22, to ssh into the VM
        {
          from = "host";
          host.port = 2222;
          guest.port = 32233;
        }
        {
          from = "host";
          guest.port = 25565;
          host.port = 25565;
        }
      ];
    };
  };
}
