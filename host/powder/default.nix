{
  flakeConfig,
  pkgs,
  ...
}: {
  imports = [
    ../shared/locale.nix
    ../shared/nix.nix
  ];

  wsl = {
    enable = true;
    defaultUser = flakeConfig.user;
    wslConf = {
      automount.root = "/mnt";
      network.hostname = flakeConfig.host;
    };
  };

  environment.systemPackages = with pkgs; [
    docker-compose
  ];

  programs = {
    dconf.enable = true;
    nix-index-database.comma.enable = true;
  };

  virtualisation = {
    containers.enable = true;
    docker = {
      enable = true;
    };
  };

  fileSystems = {
    "/mnt/c" = {
      device = "C:";
      fsType = "drvfs";
    };
    "/mnt/y" = {
      device = "Y:";
      fsType = "drvfs";
    };
    "/mnt/n" = {
      device = "N:";
      fsType = "drvfs";
    };
    "/mnt/o" = {
      device = "O:";
      fsType = "drvfs";
    };
  };

  systemd.tmpfiles.rules = [
    "L+ /c - - - - /mnt/c"
    "L+ /y - - - - /mnt/y"
    "L+ /n - - - - /mnt/n"
    "L+ /o - - - - /mnt/o"
    "L+ /job - - - - /mnt/y"
    "L+ /share - - - - /mnt/n"
    "L+ /tech - - - - /mnt/o"
  ];

  users.users.${flakeConfig.user}.extraGroups = [
    "docker"
  ];

  system.stateVersion = "23.11";
}
