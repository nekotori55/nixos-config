{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkForce;
in
{
  virtualisation.vmVariant = {
    networking.hostName = mkForce "brittle-hollow-vm";

    services.xray.enable = mkForce false;
    services.frp.instances.minecraft.enable = mkForce false;

    users.users.nekotori55.hashedPasswordFile = mkForce null;
    users.users.nekotori55.password = mkForce "vm";

    virtualisation = {
      memorySize = 1024 * 8;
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
