{
  config,
  pkgs,
  ...
}: let
  username = "nekotori55";
in {
  modules = {
    programs = {
      cli = {
        archive-tools.enable = true;
        nh = {
          enable = true;
          clean = true;
        };
        tmux = {
          enable = true;
          # autostart = true;
        };
      };
      gui = {
        gaming = {
          minecraft.enable = true;
          osu.enable = true;
          steam.enable = true;
        };
        dnd-tools.enable = true;
        # wireshark.enable = true;
        gnome-boxes.enable = true;
      };
    };
    services = {
      agenix.enable = true;
      agenix.install-cli = true;

      solaar.enable = true;
      ssh.enable = true;
      throne.enable = true;
      kde-connect.enable = true;

      printing.enable = true;

      docker.enable = true;

      plymouth = {
        enable = true;
        theme = "abstract_ring";

        themePackages = with pkgs; [
          # By default we would install all themes
          (adi1090x-plymouth-themes.override {
            selected_themes = ["abstract_ring"];
          })
        ];
      };

      home-manager = {
        enable = true;
        users.${username} = import ./home-modules.nix;
      };
    };

    session = {
      dm.sddm.enable = true;
      desktop.plasma.enable = true;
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
