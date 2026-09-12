{
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    # archives
    zip
    unzip
    unrar

    # misc
    chafa
    libnotify
    sshfs

    # utils
    dust
    duf
    fd
    file
    jaq
    ripgrep
    ripdrag
    wl-clipboard
  ];

  programs = {
    eza.enable = true;

    ssh = {
      enable = true;
      enableDefaultConfig = false;

      settings = {
        "github.com" = {
          User = "git";
          HostName = "github.com";
          IdentityFile = "~/.ssh/id_0xp";
          IdentitiesOnly = true;
        };

        "*" = {
          AddKeysToAgent = "yes";
          CheckHostIP = true;
          Compression = false;
          ControlMaster = "no";
          ControlPath = "~/.ssh/master-%r@%n:%p";
          ControlPersist = "no";
          ForwardAgent = false;
          ForwardX11 = false;
          ForwardX11Trusted = false;
          HashKnownHosts = false;
          IdentitiesOnly = false;
          ServerAliveCountMax = 3;
          ServerAliveInterval = 0;
          UserKnownHostsFile = "~/.ssh/known_hosts";
        };
      };
    };
  };
}
