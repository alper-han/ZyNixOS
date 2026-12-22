{ config, ... }:
{
  # Enabled by `nvidia = true` in variables.nix. Containers request the GPU with
  # the CDI device nvidia.com/gpu=all.
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia-container-toolkit.enable = true;

  nixpkgs.config = {
    nvidia.acceptLicense = true;
    allowUnfreePackages = [ "nvidia-x11" ];
  };

  # RTD3 powers the card off while idle. On Linux 7.3 it needs driver 620.85.02
  # or newer, and the mainboard must provide ACPI _PR3; check with
  # `cat /proc/driver/nvidia/gpus/*/power`.
  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.latest;
    open = true;
    modesetting.enable = false;
    nvidiaSettings = false;
    # The persistence daemon would keep the GPU awake.
    nvidiaPersistenced = false;
    moduleParams.nvidia.NVreg_DynamicPowerManagement = "0x02";
  };

  # Desktop cards need runtime power management enabled for every PCI function.
  services.udev.extraRules = ''
    ACTION=="add|bind", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", TEST=="power/control", ATTR{power/control}="auto"
  '';
}
