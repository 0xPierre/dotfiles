# WireGuard full tunnel + Tailscale

The `wg-HOMELAB` WireGuard connection is managed by NetworkManager (imperative, not declared in this repo, since it holds a private key). It's a full tunnel, which breaks Tailscale unless the profile carries two extra routing rules.

## Problem

NetworkManager routes a full-tunnel WireGuard connection with policy rules:

```
5208: from all lookup main suppress_prefixlength 0
5209: not from all fwmark 0xca6c lookup 51820   # default dev wg-HOMELAB
```

Tailscale keeps its routes in table 52, behind rules at 5210–5270. Rule 5209 matches first, so:

- tailnet addresses (`100.64.0.0/10`) and MagicDNS (`100.100.100.100`) go into `wg-HOMELAB` instead of `tailscale0`;
- Tailscale's own traffic (DERP, control, peer UDP, marked `0x80000`) is tunnelled through home.

Check with:

```
ip route get 100.100.100.100   # broken: dev wg-HOMELAB table 51820
```

## Fix

Add rules to the WireGuard profile, ahead of 5208:

```
nmcli connection modify wg-HOMELAB ipv4.routing-rules \
  "priority 5200 to 100.64.0.0/10 table 52, priority 5201 fwmark 0x80000/0xff0000 table 254"
```

- **5200**: tailnet traffic uses Tailscale's table.
- **5201**: Tailscale's own packets use the main table, so they leave over the physical link directly.

Reconnect the VPN from the network menu (nmcli can't prompt for the private key stored in the keyring), then:

```
ip route get 100.100.100.100   # expected: dev tailscale0 table 52
```

IPv6 needs nothing: the profile has `ipv6.method ignore`, so NetworkManager adds no v6 rule in front of Tailscale's.

Re-run the `nmcli` command whenever the profile is recreated. The same applies to any other full-tunnel WireGuard/VPN profile.
