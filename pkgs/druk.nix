# druk (druk.sh): terminal code editor, from the official release tarball.
# Not in nixpkgs. Upstream ships a Bun-compiled binary that only links glibc;
# its JS payload lives in the `.bun` ELF section, so it is patched (interpreter
# + RPATH) but never stripped.
#
# To update: bump `version` and take the sha256 GitHub shows for
# druk-linux-x64.tar.gz on the release page, converted with
#   nix hash convert --hash-algo sha256 --to sri <hex>
# `druk update` won't work: the binary lives in the read-only store.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:

stdenv.mkDerivation rec {
  pname = "druk";
  version = "1.40.1";

  src = fetchurl {
    url = "https://github.com/letstri/druk/releases/download/v${version}/druk-linux-x64.tar.gz";
    hash = "sha256-y8z8vb/aLMoIR1+hCculIEpTIQtyKJG5hsuxyqQlSwM=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [ autoPatchelfHook ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 druk $out/bin/druk
    install -Dm644 THIRD_PARTY_NOTICES.md $out/share/doc/druk/THIRD_PARTY_NOTICES.md
    runHook postInstall
  '';

  meta = {
    description = "Code editor that lives in your terminal";
    homepage = "https://druk.sh";
    license = lib.licenses.mit;
    mainProgram = "druk";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
