{
  username = "zynix";
  hostname = "Desktop";
  terminal = "kitty"; # kitty | alacritty
  editor = "kate"; # vscode | kate
  fileManager = "thunar"; # thunar | yazi
  displayManager = "sddm"; # sddm | greetd
  sddmTheme = "purple_leaves"; # astronaut | black_hole | purple_leaves
  bootLoader = "limine"; # limine | grub
  defaultWallpaper = "evening-sky.jpg";
  shell = "zsh"; # bash | zsh
  games = true;

  videoDriver = "nvidia"; # nvidia | amdgpu | intel | none
  bluetoothSupport = true;
  isLaptop = false;
  powerManager = "none"; # cpufreq | tlp | none

  locale = "en_US.UTF-8";
  timezone = "Europe/Istanbul"; # IANA timezone
  kbdLayout = "tr"; # XKB layout code
  kbdVariant = "";
  consoleKeymap = "trq";
}
