# WireGuard full tunnel + Tailscale

The home VPN is a plain `wg-quick` config kept outside this repo (it holds the private key): `~/Documents/VPNs/wg-HOMELAB.conf`, used with `sudo wg-quick up|down <file>`. It's a full tunnel (`AllowedIPs = 0.0.0.0/0`), which breaks Tailscale unless the config adds two routing rules.

## Problem

For a full tunnel, `wg-quick` adds policy rules without a priority, so the kernel slots them just ahead of the lowest existing one, which is Tailscale's:

```
5208: from all lookup main suppress_prefixlength 0
5209: not from all fwmark 0xca6c lookup 51820   # default dev wg-HOMELAB
5210…5270: Tailscale's rules (table 52 holds the tailnet routes)
```

Rule 5209 matches first, so:

- tailnet addresses (`100.64.0.0/10`) and MagicDNS (`100.100.100.100`) go into `wg-HOMELAB` instead of `tailscale0`: names resolve, pings hang;
- Tailscale's own traffic (DERP, control, peer UDP, marked `0x80000`) is tunnelled through home.

Check with:

```
ip route get 100.100.100.100   # broken: dev wg-HOMELAB table 51820
```

## Fix

In the `[Interface]` section of the config:

```ini
PostUp = ip -4 rule add pref 5200 to 100.64.0.0/10 table 52; ip -4 rule add pref 5201 fwmark 0x80000/0xff0000 table main
PostDown = ip -4 rule del pref 5200; ip -4 rule del pref 5201
```

- **5200**: tailnet traffic uses Tailscale's table.
- **5201**: Tailscale's own packets use the main table, so they leave over the physical link directly.

Both are ahead of anything `wg-quick` adds, whatever order the VPN and Tailscale come up in. Then restart the tunnel and check:

```
sudo wg-quick down ~/Documents/VPNs/wg-HOMELAB.conf
sudo wg-quick up ~/Documents/VPNs/wg-HOMELAB.conf
ip route get 100.100.100.100   # expected: dev tailscale0 table 52
```

IPv6 needs nothing: the config only tunnels IPv4, so no v6 rule lands in front of Tailscale's.

The config must stay `chmod 600`: it contains the private key.

### NetworkManager

There is also an imported `wg-HOMELAB` NetworkManager profile (`/etc/NetworkManager/system-connections/`). If the tunnel is brought up through NetworkManager instead, the same rules go on the profile:

```
nmcli connection modify wg-HOMELAB ipv4.routing-rules \
  "priority 5200 to 100.64.0.0/10 table 52, priority 5201 fwmark 0x80000/0xff0000 table 254"
```
