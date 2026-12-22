{
  host,
  lib,
  modulesPath,
  pkgs,
  ...
}:
let
  vars = import ./variables.nix;
  resolveFlake = import ../../modules/scripts/resolve-flake.nix { inherit pkgs; };
in
{
  # Headless host: the shared desktop modules are deliberately not imported.
  imports = [
    (modulesPath + "/profiles/minimal.nix")
    ./hardware-configuration.nix
    ./hardware-policy.nix
    ./host-packages.nix
    ./network.nix
    ./podman.nix
    ./tmux.nix
    ../../modules/core/ssh.nix
  ]
  ++ lib.optional vars.nvidia ./nvidia.nix;

  # Unlike the shared default, this host accepts a key or the account password.
  services.openssh.settings = {
    PasswordAuthentication = lib.mkForce true;
    AuthenticationMethods = lib.mkForce "any";
  };

  users.users.${vars.username} = {
    isNormalUser = true;
    uid = 1000;
    extraGroups = [ "wheel" ];
    shell = pkgs.zsh;
  };

  security = {
    apparmor.enable = true;
    protectKernelImage = true;
    sudo.execWheelOnly = true;
  };

  programs = {
    nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = "--keep-since 14d --keep 3";
      };
    };
    starship.enable = true;
    zsh = {
      enable = true;
      autosuggestions.enable = true;
      syntaxHighlighting.enable = true;
      # No per-user zshrc is managed here; skip the first-run wizard.
      shellInit = "zsh-newuser-install() { :; }";
    };
  };

  environment.systemPackages = [
    resolveFlake
    (import ../../modules/scripts/rebuild.nix { inherit host pkgs resolveFlake; })
    (import ../../modules/scripts/rollback.nix { inherit pkgs resolveFlake; })
  ];

  services.journald.settings.Journal = {
    SystemMaxUse = "500M";
    MaxRetentionSec = "14day";
  };
  systemd.coredump.settings.Coredump.Storage = "none";

  zramSwap.enable = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
    trusted-users = [ "root" ];
    allowed-users = [ vars.username ];
  };

  time.timeZone = vars.timezone;
  i18n.defaultLocale = vars.locale;
  console.keyMap = vars.consoleKeymap;

  system.stateVersion = "27.05";
}
