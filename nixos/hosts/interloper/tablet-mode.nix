{ pkgs, ... }:
let
  python = pkgs.python3.withPackages (
    ps: with ps; [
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

  detection-script = pkgs.writeText "tablet-mode.py" ''
    import math
    import time
    from evdev import UInput, ecodes as e
    from pathlib import Path

    DEVICES = [
        "/sys/bus/iio/devices/iio:device0",  # lid
        "/sys/bus/iio/devices/iio:device1",  # base
    ]

    override = Path("${override-file}")

    ui = UInput({e.EV_SW: [e.SW_TABLET_MODE]}, name="Teclast F5")
    state = 0
    candidate = None
    count = 0

    def read(path):
        return [
            int(open(f"{path}/in_accel_{axis}_raw").read())
            for axis in "xyz"
        ]

    def set_tablet_mode(enabled):
        global state
        if enabled != state:
            state = enabled
            ui.write(e.EV_SW, e.SW_TABLET_MODE, state)
            ui.syn()
            print("Tablet mode" if state else "Laptop mode")


    def classify(a, b):
        if a[0] < -350 and b[0] < -350:
            return 1

        cross = a[0] * b[2] - a[2] * b[0]
        dot = a[0] * b[0] + a[2] * b[2]

        if math.hypot(a[0], a[2]) < 100:
            return None
        if math.hypot(b[0], b[2]) < 100:
            return None

        # angle = math.degrees(math.atan2(abs(cross), dot))
        angle = math.degrees(math.atan2(abs(cross), abs(dot)))

        if angle > 150:
            return 1
        if angle < 90:
            return 0
        return None

    try:
        while True:
            mode = override.read_text().strip() if override.exists() else "auto"

            if mode == "on":
                new = 1

            elif mode == "off":
                new = 0

            else:
                a, b = map(read, DEVICES)

                cross = a[0]*b[2] - a[2]*b[0]
                dot = a[0]*b[0] + a[2]*b[2]

                new = state

                if math.hypot(a[0], a[2]) > 50 and math.hypot(b[0], b[2]) > 50:
                    angle = math.degrees(math.atan2(abs(cross), abs(dot)))
                    new = 1 if angle > 150 else 0 if angle < 140 else state

            if new != state:
                state = new
                ui.write(e.EV_SW, e.SW_TABLET_MODE, state)
                ui.syn()
                print("Tablet mode" if state else "Laptop mode", flush=True)

            time.sleep(0.25)
        
    except KeyboardInterrupt:
        pass
    finally:
        ui.close()
  '';
in
{
  systemd.services.tablet-mode = {
    description = "Teclast F5 Tablet Mode";
    wantedBy = [ "multi-user.target" ];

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
