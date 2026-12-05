{ user, ... }:

{
  virtualisation.incus.enable = true;

  # incus serves DHCP and DNS to its instances on this bridge
  networking.firewall.trustedInterfaces = [ "incusbr0" ];

  users.users.${user}.extraGroups = [ "incus-admin" ];
}
