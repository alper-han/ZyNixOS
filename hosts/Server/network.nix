{ pkgs, ... }:
let
  inherit (import ./variables.nix) hostname;
  interface = "enp39s0";
in
{
  networking = {
    hostName = hostname;
    useNetworkd = true;
    useDHCP = false;
    # AdGuard Home runs in a container; the public resolver keeps the host
    # working while that container is down.
    nameservers = [
      "127.0.0.1"
      "1.1.1.1"
    ];

    nftables.enable = true;
    # SSH opens its own port in modules/core/ssh.nix.
    firewall = {
      enable = true;
      allowedTCPPorts = [
        53 # AdGuard Home
        80 # Nginx Proxy Manager
        443
      ];
      allowedUDPPorts = [ 53 ];
    };
  };

  # Port 53 belongs to AdGuard Home.
  services.resolved.enable = false;

  systemd.network.networks."10-lan" = {
    matchConfig.Name = interface;
    address = [ "192.168.0.200/24" ];
    routes = [ { Gateway = "192.168.0.1"; } ];
    networkConfig.IPv6AcceptRA = true;
  };

  systemd.services.force-gigabit = {
    description = "Limit ${interface} to 1 Gbps full duplex";
    wantedBy = [ "multi-user.target" ];
    after = [ "sys-subsystem-net-devices-${interface}.device" ];
    wants = [ "sys-subsystem-net-devices-${interface}.device" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.ethtool}/bin/ethtool -s ${interface} speed 1000 duplex full autoneg on";
    };
  };

  boot = {
    kernelModules = [ "tcp_bbr" ];
    kernel.sysctl = {
      "net.core.default_qdisc" = "fq";
      "net.ipv4.tcp_congestion_control" = "bbr";
      "net.ipv4.tcp_mtu_probing" = 1;

      "kernel.sysrq" = 0;
      "kernel.kptr_restrict" = 2;
      "kernel.dmesg_restrict" = 1;
      "kernel.unprivileged_bpf_disabled" = 1;
      "kernel.yama.ptrace_scope" = 1;
      "net.core.bpf_jit_harden" = 2;
      "net.ipv4.conf.all.accept_redirects" = 0;
      "net.ipv4.conf.default.accept_redirects" = 0;
      "net.ipv4.conf.all.send_redirects" = 0;
      "net.ipv4.conf.default.send_redirects" = 0;
      "net.ipv6.conf.all.accept_redirects" = 0;
      "net.ipv6.conf.default.accept_redirects" = 0;
    };
  };
}
