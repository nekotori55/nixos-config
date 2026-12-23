{
  hostname,
  lib,
  config,
  ...
}:
let
  hosts = "~/.config/nixos/nixos/hosts";
in
{
  options.modules.settings.aliases = {
    enable = lib.mkEnableOption "a collection of personal aliases";
  };

  config = {
    home.shellAliases = lib.mkIf config.modules.settings.aliases.enable {
      # Config related aliases
      config = "cd ~/.config/nixos; hx ./flake.nix";
      configdir = "cd ~/.config/nixos";
      c = "config";
      cc = "configdir";
      home = "cd ~/.config/nixos/home; hx ./home.nix";
      hostconfig = "cd ~/.config/nixos/nixos/hosts/${hostname}; hx ./host.nix";
      h = "hostconfig";
      hh = "cd ${hosts}; hx .";

      # useful aliases
      tmpd = "cd `mktemp -d`";

      # nix dev aliases
      dev = "nix develop";
      flakeparts-init = "nix flake init -t github:hercules-ci/flake-parts";

      # git aliases
      gg = "git status";
      gd = "git diff";
      gds = "git diff --staged";
    };
  };
}
