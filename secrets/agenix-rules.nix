let
  ssh-keys = import ../keys.nix;

  inherit (ssh-keys) workstations servers;
  inherit (workstations) ash-twin interloper;

  workstationKeys = builtins.attrValues workstations;
in
{
  # TODO move passwords to per-host secrets folder
  # Host passwords
  "passwords/ash-twin.age".publicKeys = [
    ash-twin
  ];
  "passwords/interloper.age".publicKeys = [
    interloper
    ash-twin
  ];

  "passwords/brittle-hollow.age".publicKeys = [
    servers.brittle-hollow
    ash-twin
  ];
  "passwords/giants-deep.age".publicKeys = [
    ash-twin
    servers.giants-deep
  ];

  # Personal services passwords
  "passwords/syncthing.age".publicKeys = workstationKeys;

  "brittle-hollow/xray.age".publicKeys = [
    servers.brittle-hollow
  ]
  ++ workstationKeys;

  "brittle-hollow/frp-token.age".publicKeys = [
    servers.brittle-hollow
    servers.giants-deep
  ]
  ++ workstationKeys;
}
