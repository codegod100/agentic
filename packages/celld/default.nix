{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  libgcc,
  versionCheckHook,
}:

let
  # Prebuilt CLI from https://github.com/denoland/celld/releases.
  # Each asset is a gzip-compressed `celld` binary (not a tarball).
  # Platforms match the official release matrix (no darwin-x86_64).
  sources = {
    x86_64-linux = {
      url = "https://github.com/denoland/celld/releases/download/v0.2.1/celld-x86_64-unknown-linux-gnu.gz";
      hash = "sha256-/0D6rpFfvBqnQobbw3+seWrYadFl8NxYnZfF6JW5m3s=";
    };
    aarch64-linux = {
      url = "https://github.com/denoland/celld/releases/download/v0.2.1/celld-aarch64-unknown-linux-gnu.gz";
      hash = "sha256-YiENescj3gLY5LHvhFzv6QlTyGeeeGXa0iPZt65yEiQ=";
    };
    aarch64-darwin = {
      url = "https://github.com/denoland/celld/releases/download/v0.2.1/celld-aarch64-apple-darwin.gz";
      hash = "sha256-cQ162HBTNzHm8Td3kjVtQOuS+9YpSaiHrBryBUicaqk=";
    };
  };

  srcAttrs =
    sources.${stdenv.hostPlatform.system}
      or (throw "celld: unsupported system ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "celld";
  version = "0.2.1";

  src = fetchurl {
    inherit (srcAttrs) url hash;
  };

  dontUnpack = true;

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ libgcc ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    gunzip -c $src > $out/bin/celld
    chmod +x $out/bin/celld
    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgram = "${placeholder "out"}/bin/celld";
  versionCheckProgramArg = "--version";
  doInstallCheck = true;

  meta = {
    description = "Self-hosted, distributed Durable Objects — run Cloudflare Workers on your own machines";
    homepage = "https://github.com/denoland/celld";
    changelog = "https://github.com/denoland/celld/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "celld";
    platforms = builtins.attrNames sources;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
