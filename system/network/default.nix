{ tailnet, ... }:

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
  networking.hosts."127.0.0.1" = [
    "api.agent.local"
    "web.agent.local"
    "local.test"
    "oui.agenty"
  ];
  networking.hosts.${tailnet.agenty} = [
    "oui.agenty.ts"
    "gateway.agenty.ts"
  ];
}
