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
    tree
    which
    yq-go

    # networking basics, the rest is in the `network` role (home/network)
    dnsutils # `dig` + `nslookup`
    ldns # replacement of `dig`, it provide the command `drill`
    mtr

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
  ];

  programs.eza.enable = true;
}
