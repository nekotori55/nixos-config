{
  config,
  lib,
  modulesPath,
  ...
}:
{
  virtualisation.vmVariant = {
    # imports = [
    #   (modulesPath + "/virtualisation/qemu-vm.nix")
    # ];

    # virtualisation.qemu.networkingOptions = [
    #   "-device e1000,netdev=net0"
    #   "-netdev user,id=net0,hostfwd=127.0.0.1:8009-:80,\${QEMU_NET_OPTS:+,$QEMU_NET_OPTS}"
    # ];

    networking.firewall.allowedTCPPorts = [ 80 ];

    virtualisation.forwardPorts = [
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
        host.port = 5080;
      }
      {
        from = "host";
        guest.port = 443;
        host.port = 5081;
      }
    ];

  };
}
