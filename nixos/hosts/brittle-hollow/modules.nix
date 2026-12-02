let
  username = "nekotori55";
in
{
  modules = {
    programs.cli.archive-tools.enable = true;
    programs.cli.tmux.enable = true;

    services = {
      agenix.enable = false;

      fail2ban.enable = true;
      ssh = {
        enable = true;
        hardening = true;
      };

      home-manager = {
        enable = true;
        users.${username}.modules.programs.cli.helix.enable = true;
      };
    };

    settings = {
      default-user = {
        enable = true;
        username = username;
      };

      nix.enable = true;
    };
  };
}
