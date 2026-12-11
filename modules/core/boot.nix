{
  config,
  host,
  lib,
  pkgs,
  ...
}:
let
  inherit (import ../../hosts/${host}/variables.nix) bootLoader;
  # Logo sits between the help line and the vertically centred menu (2560x1440, 2x font).
  limineWallpaper = pkgs.runCommandLocal "limine-wallpaper.png" { } ''
    ${pkgs.imagemagick}/bin/magick -size 2560x1440 xc:'#1e1e2e' \
      \( ${pkgs.callPackage ../themes/wallpaper-source.nix { }}/brands/os/catppuccin/nix-black-4k__zhichaoh-catppuccin-wallpapers__1d165878a0.webp \
         -fuzz 3% -trim +repage -resize x220 \) \
      -gravity north -geometry +0+330 -composite -depth 8 $out
  '';
in
{
  boot = {
    supportedFilesystems = [
      "ntfs"
      "exfat"
      "ext4"
      "vfat"
      "btrfs"
    ];
    tmp.cleanOnBoot = true;

    # Generic fallback; host hardware policy may intentionally override this.
    kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-lto;
    kernelParams = [
      "preempt=full"
      # Avoid auto-activating raw GPT swap; declared swapDevices still use fstab.
      "systemd.gpt_auto=0"
      "zswap.enabled=0"
      "quiet"
      "splash"
      "boot.shell_on_fail"
      "udev.log_priority=3"
      "rd.systemd.show_status=auto"
    ];

    kernelModules = [ "ntsync" ];
    consoleLogLevel = 3;
    initrd = {
      enable = true;
    };

    loader = {
      efi.canTouchEfiVariables = true;
      efi.efiSysMountPoint = "/boot";
      timeout = if bootLoader == "limine" then 1 else 5;
      systemd-boot.enable = false;
      limine = {
        enable = bootLoader == "limine";
        enableNg = true;
        maxGenerations = lib.mkDefault 5;
        additionalFiles."efi/memtest86plus/mt86plus.efi" = "${pkgs.memtest86plus}/mt86plus.efi";
        extraEntries = ''
          /Memtest86+
              protocol: efi
              path: boot():/efi/memtest86plus/mt86plus.efi
        '';
        # Catppuccin Macchiato
        style = {
          wallpapers = [ limineWallpaper ];
          interface = {
            branding = "ZyNixOS";
            brandingColor = "c6a0f6";
            helpColor = "a6da95";
            helpColorBright = "eed49f";
          };
          graphicalTerminal = {
            palette = "24273a;ed8796;a6da95;eed49f;8aadf4;f5bde6;8bd5ca;cad3f5";
            brightPalette = "5b6078;ed8796;a6da95;eed49f;8aadf4;f5bde6;8bd5ca;cad3f5";
            foreground = "cad3f5";
            brightForeground = "cad3f5";
            background = "ff1e1e2e";
            brightBackground = "5b6078";
          };
        };
      };
      grub = lib.mkMerge [
        {
          enable = bootLoader == "grub";
          configurationLimit = 5;
          device = "nodev";
          efiSupport = true;
          efiInstallAsRemovable = false;
          useOSProber = false;
          memtest86.enable = true;
          gfxmodeEfi = "auto";
        }
        (lib.mkIf config.boot.loader.grub.enable {
          theme = pkgs.stdenv.mkDerivation {
            pname = "distro-grub-themes";
            version = "3.1";
            src = pkgs.fetchFromGitHub {
              owner = "AdisonCavani";
              repo = "distro-grub-themes";
              rev = "v3.1";
              hash = "sha256-ZcoGbbOMDDwjLhsvs77C7G7vINQnprdfI37a9ccrmPs=";
            };
            installPhase = "cp -r customize/nixos $out";
          };
        })
      ];
    };

    plymouth = {
      enable = true;
      font = "${pkgs.dejavu_fonts}/share/fonts/truetype/DejaVuSans.ttf";
      themePackages = [ pkgs.catppuccin-plymouth ];
      theme = "catppuccin-macchiato";
    };

    binfmt.registrations.appimage = {
      wrapInterpreterInShell = false;
      interpreter = "${pkgs.appimage-run}/bin/appimage-run";
      recognitionType = "magic";
      offset = 0;
      mask = ''\xff\xff\xff\xff\x00\x00\x00\x00\xff\xff\xff'';
      magicOrExtension = ''\x7fELF....AI\x02'';
    };
  };
}
