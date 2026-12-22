{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    btop
    curl
    git
    jq
    kitty.terminfo # SSH sessions from Kitty
    lm_sensors
    ncdu
    rsync
    unzip
  ];
}
