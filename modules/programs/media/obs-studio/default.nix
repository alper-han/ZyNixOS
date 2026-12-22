{ host, pkgs, ... }:
let
  inherit (import ../../../../hosts/${host}/variables.nix) videoDriver;
in
{
  home-manager.sharedModules = [
    (_: {
      programs.obs-studio = {
        enable = true;
        # cudaSupport adds the driver runpath so obs-nvenc can load libnvidia-encode.so.1.
        package = pkgs.obs-studio.override { cudaSupport = videoDriver == "nvidia"; };
        plugins = with pkgs.obs-studio-plugins; [
          obs-vkcapture
          obs-pipewire-audio-capture
        ];
      };
    })
  ];
}
