{
  virtualisation.virtualbox.host.enable = true;

  # USB passthrough: /dev/vboxusb/* is root:vboxusers 0660
  users.users."pi".extraGroups = [ "vboxusers" ];
}
