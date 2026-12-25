{ lib, ... }:
{
  imports = [
    ./bluetooth.nix
    ./filesystems.nix
    ./boot.nix
    ./audio.nix
    ./kernel.nix
    ./touchpad.nix
  ];

  powerManagement.enable = true;
  hardware.enableRedistributableFirmware = lib.mkDefault true;

  hardware.sensor.iio.enable = true;
  services.libinput.enable = true;
}
