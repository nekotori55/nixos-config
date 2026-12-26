{
  config,
  lib,
  ...
}: {
  hardware.bluetooth = {
    enable = true;

    # settings = {
    # General = {
    # Enable = "Source,Sink,Media,Socket";
    # };
    # };
  };

  boot.extraModprobeConfig = ''
    options btusb autosuspend=0
  '';

  services.udev.extraRules = lib.mkIf (config.specialisation != {}) ''
    SUBSYSTEM=="usb", ATTR{idVendor}=="0bda", ATTR{idProduct}=="b00c", ATTR{authorized}="0"
  '';
}
