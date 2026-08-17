{
  lib,
  stdenv,
  fetchurl,
  versionCheckHook,
}:

let
  # Prebuilt static (Linux musl) / native (macOS) binaries from GitHub releases.
  # Asset names: whetuu-v{version}-{target}.tar.gz — each archive is a single `whetuu`.
  sources = {
    x86_64-linux = {
      url = "https://github.com/yamafaktory/whetuu/releases/download/v0.1.12/whetuu-v0.1.12-x86_64-linux-musl.tar.gz";
      hash = "sha256-J9+u7QB6zOR/WPDJKvDd+NWUuk3qKz2kMUZ73DarC4o=";
    };
    aarch64-linux = {
      url = "https://github.com/yamafaktory/whetuu/releases/download/v0.1.12/whetuu-v0.1.12-aarch64-linux-musl.tar.gz";
      hash = "sha256-UcT7RpqysHYCt32soNzwuUUWTZToVHFyx7NPhcsAIJ4=";
    };
    x86_64-darwin = {
      url = "https://github.com/yamafaktory/whetuu/releases/download/v0.1.12/whetuu-v0.1.12-x86_64-macos.tar.gz";
      hash = "sha256-n3rQaY0j3bky1oKa0DWu/j1poFFzrhfYLxRpnJE75SY=";
    };
    aarch64-darwin = {
      url = "https://github.com/yamafaktory/whetuu/releases/download/v0.1.12/whetuu-v0.1.12-aarch64-macos.tar.gz";
      hash = "sha256-3Uy2s7Dn6XieADD2VbK2Lrjy3hxfvKao4dLECVxKTNo=";
    };
  };

  srcAttrs =
    sources.${stdenv.hostPlatform.system}
      or (throw "whetuu: unsupported system ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "whetuu";
  version = "0.1.12";

  src = fetchurl {
    inherit (srcAttrs) url hash;
  };

  # Archive root is just the `whetuu` binary (no directory wrapper).
  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    install -Dm755 whetuu $out/bin/whetuu
    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgram = "${placeholder "out"}/bin/whetuu";
  versionCheckProgramArg = "--version";
  doInstallCheck = true;

  meta = {
    description = "Opinionated, zero-config cross-shell prompt written in Zig";
    homepage = "https://github.com/yamafaktory/whetuu";
    changelog = "https://github.com/yamafaktory/whetuu/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "whetuu";
    platforms = builtins.attrNames sources;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
