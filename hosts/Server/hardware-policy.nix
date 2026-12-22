{ pkgs, ... }:
{
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelParams = [
      "amd_pstate=active"
      "nmi_watchdog=0"
    ];
    tmp.cleanOnBoot = true;
    loader = {
      efi.canTouchEfiVariables = true;
      timeout = 1;
      systemd-boot = {
        enable = true;
        editor = false;
        configurationLimit = 3;
      };
    };
  };

  # Idle power: let devices suspend at runtime and bias the CPU towards efficiency.
  powerManagement.powertop.enable = true;
  systemd.tmpfiles.rules = [
    "w /sys/devices/system/cpu/cpufreq/policy*/energy_performance_preference - - - - balance_power"
  ];

  services = {
    fstrim.enable = true;
    smartd.enable = true;
  };
}
