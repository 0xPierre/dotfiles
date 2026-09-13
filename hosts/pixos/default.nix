{
  pkgs,
  ...
}:

{
  imports = [
    ./hardware-rog.nix
    ../../modules/desktop
    ../../modules/hardware/nvidia.nix
    ../../modules/hardware/asus-rog.nix
  ];

  # * GPU
  hardware.nvidia.prime = {
    amdgpuBusId = "PCI:9@0:0:0";
    nvidiaBusId = "PCI:1@0:0:0";
  };

  # * BOOT
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.grub.useOSProber = true;
  boot.initrd.systemd.enable = true;
  boot.initrd.luks.devices."luks-68378a77-352e-43eb-b788-37651a167357".device =
    "/dev/disk/by-uuid/68378a77-352e-43eb-b788-37651a167357";
  boot.kernel.sysctl = {
    # Set Max PID
    "kernel.pid_max" = "1048576"; # 2^20
    # Hide kernel addresses in /proc and other interfaces, even for privileged users
    "kernel.kptr_restrict" = 2;
    # Restrict access to dmesg buffer
    "kernel.dmesg_restrict" = 1;
    # Restrict access to perf_event_open system call
    "kernel.perf_event_paranoid" = "2";
    # Enable Address Space Layout Randomization (ASLR)
    "kernel.randomize_va_space" = "2";
    # Disable Magic SysRq key (prevents magical system requests)
    "kernel.sysrq" = "0";
    # Restrict use of BPF (Berkeley Packet Filter) to privileged users
    "kernel.unprivileged_bpf_disabled" = "1";
    # Kernel panic on unexpected kernel behavior (e.g., oops)
    "kernel.panic_on_oops" = "1";
    # Disable loading of kernel modules
    # "kernel.modules_disabled" = 1 N
    # Enable and configure the Yama Linux Security Module"
    "kernel.yama.ptrace_scope" = 1;
    # Harden the JIT compiler for BPF
    "net.core.bpf_jit_harden" = 2;
    # Disable IP forwarding (no routing between interfaces)
    "net.ipv4.ip_forward" = "0";
    # Reject packets with source address 127/8 (loopback network)
    "net.ipv4.conf.all.accept_local" = "0";
    # Disable ICMP redirects (prevents potential traffic redirection)
    "net.ipv4.conf.all.accept_redirects" = "0";
    "net.ipv4.conf.default.accept_redirects" = "0";
    "net.ipv4.conf.all.secure_redirects" = "0";
    "net.ipv4.conf.default.secure_redirects" = "0";
    # Disable shared media detection (useful for preventing misconfiguration)
    "net.ipv4.conf.all.shared_media" = "0";
    "net.ipv4.conf.default.shared_media" = "0";
    # Disable kernel ARP management across interfaces (security for high-availability setups)
    "net.ipv4.conf.all.arp_filter" = "1";
    # Respond to ARP requests only if source and destination are on the same network
    "net.ipv4.conf.all.arp_ignore" = "2";
    # Refuse routing of packets with loopback addresses as source or destination
    "net.ipv4.conf.all.route_localnet" = "0";
    # Drop Gratuitous ARP (prevents ARP poisoning attacks)
    "net.ipv4.conf.all.drop_gratuitous_arp" = "1";
    # Disable sending ICMP redirects (normal for routers but unnecessary for end hosts)
    "net.ipv4.conf.default.send_redirects" = "0";
    "net.ipv4.conf.all.send_redirects" = "0";
    # Ignore bogus ICMP error responses (RFC 1122)
    "net.ipv4.icmp_ignore_bogus_error_responses" = "1";
    # Increase the range for ephemeral ports (for better security)
    "net.ipv4.ip_local_port_range" = "32768 65535";
    # Enable RFC 1337 compliance (prevents TCP timestamp attacks)
    "net.ipv4.tcp_rfc1337" = "1";
    # Enable SYN cookies (prevents SYN flood attacks)
    "net.ipv4.tcp_syncookies" = "1";
    # Disable coredumps for setuid executables
    "fs.suid_dumpable" = "0";
    # Prevent opening FIFOs and regular files not owned by the user in sticky directories
    "fs.protected_fifos" = "2";
    "fs.protected_regular" = "2";
    # Restrict the creation of symbolic links to files owned by the user
    "fs.protected_symlinks" = "1";
    # Restrict the creation of hard links to files owned by the user
    "fs.protected_hardlinks" = "1";
    "net.ipv6.conf.all.accept_redirects" = 0;
    "net.ipv6.conf.default.accept_redirects" = 0;
    "net.ipv6.conf.all.accept_source_route" = 0;
    # Not adding rp_filter here because tailscale routing features to client is already doing it
  };
  # From securix
  boot.kernelParams = [
    "l1tf=full,force" # Enable full mitigation for L1 Terminal Fault (L1TF), including disabling SMT
    "page_poison=on" # Enable poisoning of freed pages to detect leaks
    "pti=on" # Force use of Page Table Isolation (PTI) for Meltdown vulnerability
    "slab_nomerge=yes" # Disable slab cache merging to complicate heap overflow attacks
    "slub_debug=FZP" # Enable slab cache debugging with specific tests
    "spec_store_bypass_disable=seccomp" # Use seccomp mitigation for Spectre v4
    "spectre_v2=on" # Force Spectre v2 mitigation
    "mds=full,nosmt" # Enable full mitigation for MDS and disable SMT (requires microcode update)
    "mce=0" # Force kernel panic on uncorrected Machine Check exceptions
    "page_alloc.shuffle=1" # Enable page allocator randomization
    "rng_core.default_quality=500" # Set HWRNG quality for TPM-based CSPRNG initialization
    "iommu=force"
  ];

  # * Networking
  networking.hostName = "pixos";
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;
  services.tailscale.useRoutingFeatures = "client";

  # * Security
  security.sudo-rs = {
    enable = true;
    execWheelOnly = true;
  };

  # * Locale and timezone
  time.timeZone = "Europe/Paris";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_FR.UTF-8";
    LC_IDENTIFICATION = "fr_FR.UTF-8";
    LC_MEASUREMENT = "fr_FR.UTF-8";
    LC_MONETARY = "fr_FR.UTF-8";
    LC_NAME = "fr_FR.UTF-8";
    LC_NUMERIC = "fr_FR.UTF-8";
    LC_PAPER = "fr_FR.UTF-8";
    LC_TELEPHONE = "fr_FR.UTF-8";
    LC_TIME = "fr_FR.UTF-8";
  };
  console.keyMap = "fr";

  # * Graphic env
  services.xserver.xkb = {
    layout = "fr";
    variant = "azerty";
  };

  # * Sound
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # * Home & Users
  users.users."pi" = {
    isNormalUser = true;
    description = "Pierre";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  # * Packages
  programs.zsh.enable = true;
  programs.firefox.enable = true;

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.symbols-only
    noto-fonts
    noto-fonts-color-emoji
  ];

  environment.systemPackages = with pkgs; [
    vim
    git
    wget
    docker-sbx
  ];
  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
    daemon.settings = {
      no-new-privileges = true;
      userland-proxy = false;
    };
  };

  # * Networking
  services.tailscale.enable = true;

  # * Nix specific
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nixpkgs.config.allowUnfree = true;
  system.stateVersion = "26.05";
}
