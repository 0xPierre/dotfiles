{ pkgs, ... }:

let
  # Allow to use signal even when changing desktop env
  signal-desktop = pkgs.symlinkJoin {
    name = "signal-desktop";
    paths = [ pkgs.signal-desktop ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/signal-desktop --add-flags "--password-store=gnome-libsecret"
    '';
  };
in
{
  imports = [
    ../../programs/browsers/brave.nix
    ../../programs/browsers/chromium.nix
    ../../programs/browsers/firefox.nix
    ../../programs/browsers/zen.nix
    ../../programs/editors/helix
    ../../programs/editors/zed
    ../../programs/games
    ../../programs/media
    ../../programs/office
    ../../programs/vicinae
  ];

  # Desktops define in modules/desktop
  desktop.gnome.enable = true;
  desktop.hyprland.enable = true;

  home.packages = with pkgs; [
    gnome-calculator
    gnome-control-center

    signal-desktop

    exegol
    claude-code

    fastfetch
    zip
    xz
    unzip
    p7zip

    # utils
    ripgrep
    jq
    yq-go
    eza
    fzf

    # networking tools
    mtr
    iperf3
    dnsutils # `dig` + `nslookup`
    ldns # replacement of `dig`, it provide the command `drill`
    aria2
    socat
    nmap
    ipcalc
    wireguard-tools
    openvpn
    freerdp

    # dev
    uv
    typst

    # misc
    cowsay
    file
    which
    tree
    gnused
    gnutar
    gawk
    zstd
    gnupg

    # nix related
    # it provides the command `nom` works just like `nix`
    # with more details log output
    nix-output-monitor
    btop
    iotop
    iftop

    # system call monitoring
    strace
    # library call monitoring
    # Tests disabled: demangle.exp fails with the current toolchain
    (ltrace.overrideAttrs { doCheck = false; })
    lsof

    # system tools
    sysstat
    lm_sensors # for `sensors` command
    ethtool
    pciutils # lspci
    usbutils # lsusb
  ];
}
