# ArtCraft apps (github.com/storytold), each run inside a bubblewrap sandbox.
#
# Inside the sandbox the app sees:
#   - $HOME: a private, per-app directory (~/.local/state/craft-sandbox/<app>)
#     where its config/cache persist; the real home is not visible
#   - the real ~/Downloads and ~/Documents/Craft (read-write), see `sharedDirs`
#   - /nix/store, /etc, the GPU, the Wayland socket; no X11, no D-Bus, no network
#   - /usr/share: fonts, spellcheck dictionaries, timezones, cursors
#
# Add an app: put its name, version and upstream sha256 in `apps`. Hashes come
# from the release page (each asset shows its sha256), converted with
#   nix hash convert --to sri sha256:<hex>
# or set `hash = lib.fakeHash;` and copy the hash from the build error.
{
  lib,
  pkgs,
  osConfig,
  ...
}:

let
  apps = {
    deckcraft = {
      version = "0.18.1";
      hash = "sha256-aN+fBA0/bEzkqQSq3sYzlh+hmSSPChqjZvpkWXrgmGc=";
    };
    gridcraft = {
      version = "0.19.1";
      hash = "sha256-WxzhCtbHotOJJJ39JZAQAUqF/OGqQsYn/EzaVxZx4iE=";
    };
    wordcraft = {
      version = "0.18.1";
      hash = "sha256-u8XBWwbUQDz9WllHW9+SZKScK88fktEjMRtQqdzjyIg=";
    };
  };

  # Relative to $HOME, mounted read-write at the same path.
  sharedDirs = [
    "Downloads"
    "Documents/Craft"
  ];

  # Becomes /usr/share inside the sandbox.
  usrShare = pkgs.symlinkJoin {
    name = "craft-sandbox-usr-share";
    paths =
      osConfig.fonts.packages
      ++ (with pkgs; [
        # Metric-compatible with the MS Office fonts, for docx/xlsx layouts.
        liberation_ttf
        carlito
        caladea
        dejavu_fonts
        noto-fonts
        hunspellDicts.en_US
        hunspellDicts.fr-moderne
        tzdata
        adwaita-icon-theme
        hicolor-icon-theme
      ]);
  };

  sandbox = pkgs.writeShellApplication {
    name = "craft-sandbox";
    runtimeInputs = [ pkgs.bubblewrap ];
    text = ''
      # usage: craft-sandbox <app> <binary> [args...]
      app="$1" bin="$2"
      shift 2

      runtime="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
      state="''${XDG_STATE_HOME:-$HOME/.local/state}/craft-sandbox/$app"
      mkdir -p "$state" ${lib.concatMapStringsSep " " (d: ''"$HOME/${d}"'') sharedDirs}

      args=(
        --unshare-all
        --die-with-parent
        --new-session
        --clearenv
        --ro-bind /nix/store /nix/store
        --ro-bind /etc /etc
        --ro-bind /run/current-system /run/current-system
        --ro-bind-try /run/opengl-driver /run/opengl-driver
        --ro-bind ${usrShare}/share /usr/share
        --ro-bind /sys /sys
        --proc /proc
        --dev /dev
        --dev-bind-try /dev/dri /dev/dri
        --tmpfs /tmp
        --dir "$runtime"
        --chmod 0700 "$runtime"
        --bind "$state" "$HOME"
        ${lib.concatMapStringsSep "\n        " (d: ''--bind "$HOME/${d}" "$HOME/${d}"'') sharedDirs}
        --setenv HOME "$HOME"
        --setenv USER "$USER"
        # File dialogs: with no D-Bus (so no portal), rfd falls back to zenity,
        # which runs inside the sandbox and only sees what the app sees.
        --setenv PATH ${pkgs.zenity}/bin:/run/current-system/sw/bin
        --setenv XDG_RUNTIME_DIR "$runtime"
        --setenv XDG_SESSION_TYPE wayland
      )

      # NVIDIA device nodes, for when the app lands on the dGPU.
      for dev in /dev/nvidia*; do
        [ -e "$dev" ] && args+=(--dev-bind "$dev" "$dev")
      done

      # Wayland only: an X11 socket would let the app read other X clients' input.
      wl="''${WAYLAND_DISPLAY:-wayland-0}"
      [[ "$wl" == /* ]] || wl="$runtime/$wl"
      if [ ! -S "$wl" ]; then
        echo "craft-sandbox: no Wayland socket at $wl" >&2
        exit 1
      fi
      args+=(--ro-bind "$wl" "$runtime/wayland-0" --setenv WAYLAND_DISPLAY wayland-0)

      for var in LANG LC_ALL LC_CTYPE LC_NUMERIC LC_TIME LC_MONETARY LC_PAPER LC_MEASUREMENT \
                 TZ XDG_CURRENT_DESKTOP XCURSOR_THEME XCURSOR_SIZE GTK_THEME; do
        [ -n "''${!var:-}" ] && args+=(--setenv "$var" "''${!var}")
      done

      exec bwrap "''${args[@]}" "$bin" "$@"
    '';
  };

  # The upstream package with its binaries replaced by sandboxed launchers;
  # desktop entries, icons and MIME types are kept as is.
  mkApp =
    name:
    { version, hash }:
    let
      pkg = pkgs.callPackage ./package.nix {
        pname = name;
        inherit version hash;
      };
    in
    pkgs.runCommand "${name}-sandboxed-${version}" { inherit (pkg) meta; } ''
      mkdir -p $out/bin $out/share
      cp -rs --no-preserve=mode ${pkg}/share/. $out/share/
      for bin in ${pkg}/bin/*; do
        cat > "$out/bin/$(basename "$bin")" <<EOF
      #!${pkgs.runtimeShell}
      exec ${lib.getExe sandbox} ${name} $bin "\$@"
      EOF
        chmod +x "$out/bin/$(basename "$bin")"
      done
    '';
in
{
  home.packages = lib.mapAttrsToList mkApp apps;
}
