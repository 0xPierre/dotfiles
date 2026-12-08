# Full-tunnel WireGuard profiles hijack tailnet routes: docs/network/wireguard-tailscale.md
{
  services.tailscale.enable = true;
  services.tailscale.useRoutingFeatures = "client";
}
