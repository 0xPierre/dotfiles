{ ... }:

{
  services.asusd.enable = true;

  # asusd and power-profiles-daemon both drive /sys/firmware/acpi/platform_profile.
  # PPD owns it (the desktop power menu talks to it), so asusd only keeps the
  # ROG-specific bits: LEDs, fan curves, battery threshold. Without this asusd
  # set Performance on AC and PPD immediately reset it to balanced, and the EPP
  # linking pinned the CPU to BalancePower on the balanced profile.
  #
  # Note: asusd rewrites this file when settings change at runtime; those edits
  # are reverted on the next rebuild.
  services.asusd.asusdConfig.text = ''
    (
        charge_control_end_threshold: 100,
        base_charge_control_end_threshold: 100,
        disable_nvidia_powerd_on_battery: true,
        ac_command: "",
        bat_command: "",
        platform_profile_linked_epp: false,
        platform_profile_on_battery: Quiet,
        change_platform_profile_on_battery: false,
        platform_profile_on_ac: Performance,
        change_platform_profile_on_ac: false,
        profile_quiet_epp: Power,
        profile_balanced_epp: BalancePower,
        profile_custom_epp: Performance,
        profile_performance_epp: Performance,
        ac_profile_tunings: {},
        dc_profile_tunings: {},
        armoury_settings: {},
    )
  '';

  # Fan curves for /etc/asusd/fan_curves.ron. The stock curves are far too lazy
  # for a 7945HX + 4070: balanced capped the fans at 99/255 (~39%) and only
  # started ramping at 47 C, so the chassis soaked heat and the CPU throttled
  # long before the fans did anything useful.
  #
  # `enabled: true` is what makes asusd actually apply a curve instead of
  # leaving the fans to the firmware -- the shipped config had it false on every
  # profile, so none of these values were in effect. PWM is 0-255.
  #
  # balanced:    ramps from 10% at 45 C to 90% at 88 C (was 1% -> 39%)
  # performance: starts at 20% and reaches 100% by 82 C (was 7% -> 74%)
  # quiet:       left on the stock near-silent curve, i.e. firmware default
  services.asusd.fanCurvesConfig.text = ''
    (
        profiles: (
            balanced: [
                (
                    fan: CPU,
                    pwm: (25, 51, 77, 102, 128, 160, 191, 229),
                    temp: (45, 52, 58, 64, 70, 76, 82, 88),
                    enabled: true,
                ),
                (
                    fan: GPU,
                    pwm: (31, 56, 82, 110, 138, 168, 199, 235),
                    temp: (45, 52, 58, 64, 70, 76, 82, 88),
                    enabled: true,
                ),
            ],
            performance: [
                (
                    fan: CPU,
                    pwm: (51, 77, 102, 128, 158, 190, 224, 255),
                    temp: (40, 46, 52, 58, 64, 70, 76, 82),
                    enabled: true,
                ),
                (
                    fan: GPU,
                    pwm: (56, 82, 110, 138, 168, 201, 232, 255),
                    temp: (40, 46, 52, 58, 64, 70, 76, 82),
                    enabled: true,
                ),
            ],
            quiet: [
                (
                    fan: CPU,
                    pwm: (2, 12, 17, 43, 58, 76, 76, 76),
                    temp: (64, 69, 74, 79, 84, 89, 89, 89),
                    enabled: false,
                ),
                (
                    fan: GPU,
                    pwm: (2, 10, 22, 43, 58, 81, 81, 81),
                    temp: (64, 69, 74, 79, 84, 89, 89, 89),
                    enabled: false,
                ),
            ],
            custom: [],
        ),
    )
  '';
}
