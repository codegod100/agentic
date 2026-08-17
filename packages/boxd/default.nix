{
  lib,
  stdenv,
  fetchurl,
  versionCheckHook,
}:

let
  # Prebuilt static CLI from https://boxd.sh/downloads/cli (see quickstart).
  # Platforms match the installer's PLATFORM matrix (no darwin-x86_64).
  sources = {
    x86_64-linux = {
      url = "https://boxd.sh/downloads/cli/boxd-linux-amd64";
      hash = "sha256-pc0GyAnZmRz8du+Vtm6bF1H39YzXUF2gNA8pBfrHVZA=";
    };
    aarch64-linux = {
      url = "https://boxd.sh/downloads/cli/boxd-linux-arm64";
      hash = "sha256-xR1opoSNi9qL9yOlUY77xbv9TVx39Dbz9b37K9odoX4=";
    };
    aarch64-darwin = {
      url = "https://boxd.sh/downloads/cli/boxd-darwin-arm64";
      hash = "sha256-h08c3r0GESZeSp3A9ak0TyMul3zLySLo+hv6Ab20a+s=";
    };
  };

  srcAttrs =
    sources.${stdenv.hostPlatform.system} or (throw "boxd: unsupported system ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "boxd";
  version = "0.2.8";

  src = fetchurl {
    inherit (srcAttrs) url hash;
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/bin/boxd
    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgram = "${placeholder "out"}/bin/boxd";
  # 0.2.x uses a subcommand; --version is no longer accepted.
  versionCheckProgramArg = "version";
  doInstallCheck = true;

  meta = {
    description = "CLI for boxd cloud VMs — create, fork, exec, and manage remote Linux machines";
    homepage = "https://boxd.sh";
    changelog = "https://docs.boxd.sh";
    # Binary-only distribution; no open-source license published with the CLI.
    license = lib.licenses.unfreeRedistributable;
    mainProgram = "boxd";
    platforms = builtins.attrNames sources;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
