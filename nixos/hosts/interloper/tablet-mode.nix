{pkgs, ...}: let
  python = pkgs.python3.withPackages (
    ps:
      with ps; [
        evdev
      ]
  );

  override-file = "/run/user/1000/tablet-mode-override";

  control-script = pkgs.writeShellScriptBin "tablet" ''
    file="${override-file}"

    case "$1" in
      on)
        echo on > "$file"
        echo "Forced tabled mode"
        ;;
      off)
        echo off > "$file"
        echo "Forced laptop mode"
        ;;
      *)
        rm -f "$file"
        echo "Automatic tablet mode enabled"
        ;;
    esac
  '';

  detection-script = pkgs.writeText "tablet-mode.py" builtins.readFile ./tablet-detection.py;
in {
  systemd.services.tablet-mode = {
    description = "Teclast F5 Tablet Mode";
    wantedBy = ["multi-user.target"];

    serviceConfig = {
      ExecStart = "${python}/bin/python ${detection-script}";

      Restart = "always";
      RestartSec = 2;
    };
  };

  environment.systemPackages = [
    control-script
  ];
}
