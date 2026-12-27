{
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkForce;
in {
  virtualisation.vmVariant = {
    networking.hostName = mkForce "giants-deep-vm";
    users.users.nekotori55.hashedPasswordFile = mkForce null;
    users.users.nekotori55.password = mkForce "vm";

    virtualisation = {
      graphics = false;
      forwardPorts = [
        # forward local port 2222 -> 22, to ssh into the VM
        {
          from = "host";
          host.port = 2222;
          guest.port = 32233;
        }

        # forward local port 80 -> 10.0.2.10:80 in the VLAN
        {
          from = "host";
          guest.port = 80;
          host.port = 8080;
        }
        {
          from = "host";
          guest.port = 443;
          host.port = 8081;
        }
      ];
    };

    # autologin on tty
    systemd.services."serial-getty@ttyS0" = {
      overrideStrategy = "asDropin";
      serviceConfig = {
        ExecStart = [
          ""
          "@${pkgs.util-linux}/sbin/agetty agetty --autologin nekotori55 --noclear %I 115200 linux"
        ];
      };
    };

    networking.firewall = {
    };

    modules.xui.enable = mkForce false;
    services.frp.instances.minecraft.enable = mkForce false;

    boot.initrd.secrets = mkForce {};
  };
}
