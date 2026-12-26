let
  lib = (import <nixpkgs> { }).lib;

  ssh-keys = import ../keys.nix;

  inherit (ssh-keys) workstations servers;

  workstationKeys = builtins.attrValues workstations;

  authorityKeys = lib.flatten [
    workstationKeys
  ];

  addKeys = k: lib.unique (k ++ authorityKeys);
in
{
  # TODO move passwords to per-host secrets folder
  "ash-twin/password.age".publicKeys = addKeys [
    workstations.ash-twin
  ];

  "ash-twin/syncthing.age".publicKeys = addKeys [
    workstations.ash-twin
  ];

  "interloper/password.age".publicKeys = addKeys [
    workstations.interloper
  ];

  "brittle-hollow/password.age".publicKeys = addKeys [
    servers.brittle-hollow
  ];

  "brittle-hollow/xray.age".publicKeys = addKeys [
    servers.brittle-hollow
  ];

  "brittle-hollow/frp-token.age".publicKeys = addKeys [
    servers.brittle-hollow
    servers.giants-deep
  ];

  "giants-deep/password.age".publicKeys = addKeys [
    servers.giants-deep
  ];
}
