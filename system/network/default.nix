{
  imports = [
    ./avahi.nix
    ./dns.nix
    ./tailscale.nix
  ];

  networking.networkmanager.enable = true;
  networking.firewall.enable = true;
  # backend for every firewall user (docker, tailscale), incus requires it
  networking.nftables.enable = true;
  networking.extraHosts = "127.0.0.1 api.agent.local\n127.0.0.1 web.agent.local";
}
