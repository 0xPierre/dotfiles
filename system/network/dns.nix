{ lib, pkgs, ... }:
let
  # escape hatch for captive portals or broken sites: the network's own resolver, in plaintext
  plain-dns = pkgs.writeShellApplication {
    name = "plain-dns";
    runtimeInputs = with pkgs; [
      iproute2
      networkmanager
      systemd
      gawk
      coreutils
    ];
    text = ''
      iface=$(ip route show default | awk '{print $5; exit}')
      case "''${1:-}" in
        on)
          read -ra servers <<< "$(nmcli -g IP4.DNS device show "$iface" | tr '|' ' ')"
          systemctl stop dnscrypt-proxy
          resolvectl dns "$iface" "''${servers[@]}"
          resolvectl domain "$iface" '~.'
          echo "plaintext DNS on $iface (''${servers[*]}), run 'plain-dns off' to go back to DoH"
          ;;
        off)
          resolvectl revert "$iface"
          systemctl start dnscrypt-proxy
          ;;
        *) echo "usage: plain-dns on|off" >&2; exit 1 ;;
      esac
      resolvectl flush-caches
    '';
  };
in
{
  # DoH to NextDNS (anonymous, unfiltered endpoint), resolved forwards everything here
  services.dnscrypt-proxy = {
    enable = true;
    settings = {
      listen_addresses = [ "127.0.0.1:53" ];
      server_names = [ "nextdns" ];
      # only used to fetch the signed resolver list, the stamp already carries the IP
      bootstrap_resolvers = [
        "45.90.28.0:53"
        "45.90.30.0:53"
      ];
      # resolved caches already, upstream example pins records for at least 40 min
      cache = false;
    };
  };

  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNS = [ "127.0.0.1" ];
      # send every query to dnscrypt-proxy, tailscale0 keeps its own ts.net routes
      Domains = [ "~." ];
      # no plaintext compiled-in fallback servers
      FallbackDNS = [ ];
      # NextDNS validates upstream, local validation breaks on some domains
      DNSSEC = false;
      LLMNR = false;
      # avahi owns mDNS
      MulticastDNS = false;
    };
  };

  # NM would hand DHCP resolvers to resolved and they'd get queried in plaintext
  networking.networkmanager = {
    dns = lib.mkForce "none";
    # separate switch, dns=none alone still pushes them to resolved
    settings.main.systemd-resolved = false;
  };

  environment.systemPackages = [ plain-dns ];
}
