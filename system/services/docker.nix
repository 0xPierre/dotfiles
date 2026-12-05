{ pkgs, user, ... }:

{
  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
    daemon.settings = {
      no-new-privileges = true;
      userland-proxy = false;
    };
  };

  environment.systemPackages = with pkgs; [
    docker-sbx
  ];

  users.users.${user}.extraGroups = [ "docker" ];
}
