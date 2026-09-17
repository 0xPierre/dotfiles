# AirPods battery, listening mode and ear detection in the bar.
# https://noctalia.dev/plugins/community/airpods
#
# Bar widget: "harveywuk/airpods:airpods"
{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Patched librepods fork required by the plugin
  # (status file + `status`, `ca:`, `onebud:`, `adaptive:` verbs).
  librepods = pkgs.librepods.overrideAttrs (old: {
    version = "0-unstable-2026-09-17";
    src = pkgs.fetchFromGitHub {
      owner = "harveywuk";
      repo = "librepods";
      rev = "4ed49df0b301ac3e6fba9c81dfbbb6726cc52201";
      hash = "sha256-Ygoqz5lnGMwZkys+Q4c4pyAUI0llvpGZ/ij5E91CkAg=";
    };
    sourceRoot = null;
    cmakeFlags = [ "-DBUILD_TESTING=OFF" ];
    buildInputs = old.buildInputs ++ [ pkgs.qt6.qtdeclarative ];
  });
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    programs.noctalia.settings.plugins.enabled = [ "harveywuk/airpods" ];

    # librepods-ctl on PATH for the plugin
    home.packages = [ librepods ];

    # AirPods daemon, adapted from the fork's librepods.service
    systemd.user.services.librepods = {
      Unit = {
        Description = "librepods AirPods daemon";
        PartOf = [ config.wayland.systemd.target ];
        After = [ config.wayland.systemd.target ];
      };
      Service = {
        Environment = "QT_LOGGING_RULES=openpods.debug=false";
        ExecStart = "${lib.getExe librepods} --headless";
        Restart = "on-failure";
        RestartSec = 5;
        UMask = "0077";
        StateDirectory = "librepods";
        StateDirectoryMode = "0700";
        ConfigurationDirectory = "AirPodsTrayApp";
        ConfigurationDirectoryMode = "0700";
        ProtectSystem = "strict";
        ProtectHome = "read-only";
        ReadWritePaths = "%t";
        PrivateTmp = true;
        NoNewPrivileges = true;
        RestrictAddressFamilies = "AF_UNIX AF_BLUETOOTH AF_NETLINK";
      };
      Install.WantedBy = [ config.wayland.systemd.target ];
    };
  };
}
