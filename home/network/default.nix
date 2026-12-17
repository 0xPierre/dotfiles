# Network and pentest tools (role `network`)
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    aria2
    exegol
    freerdp
    iperf3
    ipcalc
    nmap
    openvpn
    socat
    wireguard-tools
  ];
}
