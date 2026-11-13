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
    p7zip
    xz
    zstd

    # misc
    chafa
    cowsay
    fastfetch
    gnupg
    libnotify
    sshfs

    # utils
    dust
    duf
    fd
    file
    fzf
    gawk
    gnused
    gnutar
    jaq
    jq
    ripgrep
    ripdrag
    tree
    which
    wl-clipboard
    yq-go

    # networking
    aria2
    dnsutils # `dig` + `nslookup`
    freerdp
    iperf3
    ipcalc
    ldns # replacement of `dig`, it provide the command `drill`
    mtr
    nmap
    openvpn
    socat
    wireguard-tools

    # monitoring
    iftop
    iotop
    lsof
    strace
    # library call monitoring
    # Tests disabled: demangle.exp fails with the current toolchain
    (ltrace.overrideAttrs { doCheck = false; })

    # system
    ethtool
    lm_sensors # for `sensors` command
    pciutils # lspci
    sysstat
    usbutils # lsusb

    # dev
    mkcert
    nodejs_22
    pnpm
    typst
    uv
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
