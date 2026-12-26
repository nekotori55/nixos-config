{
  config,
  lib,
  pkgs,
  ...
}: let
  try-fix-touchpad = ''
    modprobe -r i2c_hid_acpi
    sleep 1
    modprobe -r i2c_hid
    sleep 1
    modprobe i2c_hid
    sleep 1
    modprobe i2c_hid_acpi
    sleep 3
  '';
in {
  powerManagement.powerUpCommands = try-fix-touchpad;
}
