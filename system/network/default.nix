{
  imports = [
    ./avahi.nix
    ./dns.nix
    ./tailscale.nix
  ];

  networking.networkmanager.enable = true;
  networking.firewall.enable = true;
  networking.extraHosts = "127.0.0.1 api.agent.local\n127.0.0.1 web.agent.local";
}
