{
  config,
  lib,
  pkgs,
  ...
}:
{
  virtualisation.vmVariant = {

    virtualisation = {
      memorySize = 1024 * 4;
      cores = 2;
      graphics = false;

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

    networking.firewall = {
      allowedTCPPorts = [ 25565 ];
      allowedUDPPorts = [ 25565 ];
    };

    systemd.services."serial-getty@ttyS0" = {
      overrideStrategy = "asDropin";
      serviceConfig = {
        ExecStart = [
          ""
          "@${pkgs.util-linux}/sbin/agetty agetty --autologin nekotori55 --noclear %I 115200 linux"
        ];
      };
    };
  };
}
