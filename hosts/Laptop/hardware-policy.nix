{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Mainline instead of the shared CachyOS default.
  boot.kernelPackages = lib.mkForce pkgs.linuxPackages_latest;
  boot.kernelParams = [
    "nowatchdog"
    "nmi_watchdog=0"
    "intel_idle.max_cstate=1"
  ];
  boot.extraModprobeConfig = ''
    options ath9k nohwcrypt=1 ps_enable=0 btcoex_enable=0
  '';

  # The proprietary module and settings tool are separate unfree packages.
  nixpkgs.config.allowUnfreePackages = [
    "nvidia-kernel-modules"
    "nvidia-settings"
  ];

  # Intel + NVIDIA hybrid graphics on the 580 legacy branch with proprietary modules.
  hardware.nvidia = {
    package = lib.mkForce config.boot.kernelPackages.nvidiaPackages.legacy_580;
    open = lib.mkForce false;
    powerManagement.enable = lib.mkForce false;
    nvidiaPersistenced = lib.mkForce false;
    nvidiaSettings = lib.mkForce true;
    prime = {
      sync.enable = true;
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  # Hyprland GPU order; the first card is the primary renderer.
  home-manager.sharedModules = [
    {
      xdg.configFile."uwsm/env-hyprland".text = ''
        export AQ_DRM_DEVICES=/dev/dri/card0:/dev/dri/card1
      '';
    }
  ];
}
