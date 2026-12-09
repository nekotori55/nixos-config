{ lib, pkgs, ... }:
{
  imports = [
    ./hardware
    ./specialisations
    ./modules.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "26.05";

  # Fixes networking
  networking.networkmanager.enable = true;

  users.users.nekotori55.extraGroups = [
    "wireshark"
    "kvm"
  ];

  # Japanese Keyboard
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      addons = [
        pkgs.fcitx5-mozc
        pkgs.kdePackages.fcitx5-qt
      ];
      waylandFrontend = true;
    };
  };

  # Replace power-profiles daemon with TLP
  # to be able to switch to battery saver mode using terminal
  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";

      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_AC = 100;
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 40;
    };
  };
  powerManagement.enable = true;
  # disable kde power management
  services.power-profiles-daemon.enable = false;

  # Some packages
  environment.systemPackages = with pkgs; [
    qbittorrent
    btop

    # (pkgs.discord-canary.override {
    #   unwrappedDiscord = pkgs.discord-canary.unwrappedDiscord.overrideAttrs (old: {
    #     nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.jq ];
    #     postInstall = (old.postInstall or "") + ''
    #       for app in $out/opt/*/; do
    #         jq --arg root "''${app}modules" '. + { disableUpdater: true, localModulesRoot: $root }' \
    #           "$app/resources/build_info.json" > build_info.json
    #         install -m444 build_info.json "$app/resources/build_info.json"
    #       done
    #     '';
    #   });
    # })
  ];

  environment.sessionVariables = {
    "KWIN_DRM_DEVICES" = lib.mkDefault "/dev/dri/card1:/dev/dri/card2";
  };

  programs.gamemode = {
    enable = true;

    settings = {
      gpu = {
        apply_gpu_optimisations = "accept-responsibility";
        gpu_device = 1;
        nv_powermizer_mode = 1;
      };
    };
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;

    settings = {
      publish = {
        # disable-publishing = false;
        # publish-addresses = true;
        # publish-workstation = true;
      };
    };
  };
}
