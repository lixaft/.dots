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
    "/mnt/job" = {
      device = "Y:";
      fsType = "drvfs";
    };
    "/mnt/share" = {
      device = "N:";
      fsType = "drvfs";
    };
    "/mnt/tech" = {
      device = "O:";
      fsType = "drvfs";
    };
  };

  systemd.tmpfiles.rules = [
    "L+ /c - - - - /mnt/c"
    "L+ /y - - - - /mnt/job"
    "L+ /n - - - - /mnt/share"
    "L+ /o - - - - /mnt/tech"
    "L+ /job - - - - /mnt/job"
    "L+ /share - - - - /mnt/share"
    "L+ /tech - - - - /mnt/tech"
    "L+ /mnt/y - - - - /mnt/job"
    "L+ /mnt/n - - - - /mnt/share"
    "L+ /mnt/o - - - - /mnt/tech"
  ];

  users.users.${flakeConfig.user}.extraGroups = [
    "docker"
  ];

  system.stateVersion = "23.11";
}
