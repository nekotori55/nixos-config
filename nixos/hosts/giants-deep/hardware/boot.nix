{
  boot.initrd = {
    availableKernelModules = [
      "virtio"
      "virtio_net"
      "virtio_blk"
      "ata_piix"
      "uhci_hcd"
      "virtio_pci"
      "virtio_scsi"
      "sd_mod"
      "sr_mod"
    ];

    secrets = {
      "/cryptkey" = "/boot/cryptkey";
    };

    # luks.devices."crypted" = {
    #   device = "/dev/vda3";
    #   keyFile = "/boot/cryptkey";
    # };
  };

  boot.loader = {
    grub = {
      enable = true;
      enableCryptodisk = true;
      efiSupport = false;
    };
  };
}
