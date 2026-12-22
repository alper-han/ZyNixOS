{
  config,
  lib,
  pkgs,
  ...
}:
let
  containerUser = "containers";
  # Fixed, because the firewall matches it. Processes that are not root inside a
  # container use the subordinate UIDs from 100000 upwards.
  containerUid = 400;
  lan = "192.168.0.0/24";
in
{
  virtualisation.podman.enable = true;

  # No API socket: access to it equals full control over the containers.
  systemd.sockets.podman.wantedBy = lib.mkForce [ ];
  systemd.user.sockets.podman.wantedBy = lib.mkForce [ ];

  # Containers get this reduced set; grant more per container with cap_add.
  virtualisation.containers.containersConf.settings.containers.default_capabilities = [
    "CHOWN"
    "DAC_OVERRIDE"
    "FOWNER"
    "KILL"
    "NET_BIND_SERVICE"
    "SETGID"
    "SETUID"
  ];

  # Rootless owner of all containers: no password, no SSH, no sudo. Escaping a
  # container only yields this account. Enter it with `containers-shell`.
  users = {
    groups.${containerUser} = { };
    users.${containerUser} = {
      uid = containerUid;
      isSystemUser = true;
      group = containerUser;
      home = "/srv/containers";
      createHome = true;
      shell = pkgs.bashInteractive;
      autoSubUidGidRange = true;
      linger = true;
    };
  };

  # Start containers whose restart policy is always or unless-stopped at boot.
  systemd.user.services.podman-restart = {
    wantedBy = [ "default.target" ];
    unitConfig.ConditionUser = containerUser;
    # newuidmap and newgidmap are setuid wrappers.
    path = [ "/run/wrappers" ];
  };

  # Weekly removal of untagged images left behind by updates.
  systemd.user.services.podman-image-prune = {
    unitConfig.ConditionUser = containerUser;
    path = [ "/run/wrappers" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${lib.getExe config.virtualisation.podman.package} image prune --force";
    };
  };
  systemd.user.timers.podman-image-prune = {
    wantedBy = [ "timers.target" ];
    unitConfig.ConditionUser = containerUser;
    timerConfig = {
      OnCalendar = "weekly";
      Persistent = true;
    };
  };

  # Lets rootless AdGuard Home and the proxy bind 53, 80 and 443 instead of
  # running them as root. Ports below 53, including SSH, stay protected.
  boot.kernel.sysctl."net.ipv4.ip_unprivileged_port_start" = 53;

  # Containers may answer LAN clients but not open connections to other LAN
  # devices, so Tailscale peers or a compromised container stop at this host.
  networking.nftables.tables.container-egress = {
    family = "inet";
    content = ''
      chain output {
        type filter hook output priority filter; policy accept;
        ct state established,related accept
        fib daddr type local accept
        meta skuid { ${toString containerUid}, 100000-4294967294 } ip daddr ${lan} reject
        meta skuid { ${toString containerUid}, 100000-4294967294 } ip6 daddr { fc00::/7, fe80::/10 } reject
        # Routed IPv6 goes through the link-local gateway; any other next hop is
        # a LAN device with a public address.
        meta skuid { ${toString containerUid}, 100000-4294967294 } rt ip6 nexthop != fe80::/10 reject
      }
    '';
  };

  environment.systemPackages = [
    pkgs.podman-compose
    (pkgs.writeShellScriptBin "containers-shell" ''
      exec sudo machinectl shell ${containerUser}@ "$@"
    '')
  ];
}
