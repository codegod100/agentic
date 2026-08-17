{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  libgcc,
  versionCheckHook,
  symlinkJoin,
}:

let
  # Prebuilt CLIs from https://github.com/baseballyama/rsvelte, published to
  # npm as @rsvelte/<tool>-<triple>. Each tool versions independently.
  mkCli =
    {
      pname,
      version,
      sources,
      # Binary filename inside the npm tarball (under package/).
      srcBin,
      # Installed $out/bin name (defaults to pname).
      bin ? pname,
      # Optional installCheckPhase body (runs after hooks). Prefer this when
      # the CLI has no --version (e.g. rsvelte-check).
      installCheck ? null,
    }:
    let
      srcAttrs =
        sources.${stdenv.hostPlatform.system}
          or (throw "${pname}: unsupported system ${stdenv.hostPlatform.system}");
    in
    stdenv.mkDerivation (
      {

        inherit pname version;

        src = fetchurl {
          inherit (srcAttrs) url hash;
        };

        # npm tarball root: package/<binary>
        sourceRoot = "package";

        nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

        buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ libgcc ];

        installPhase = ''
          runHook preInstall
          install -Dm755 ${srcBin} $out/bin/${bin}
          runHook postInstall
        '';

        doInstallCheck = true;

        meta = {
          homepage = "https://github.com/baseballyama/rsvelte";
          license = lib.licenses.mit;
          mainProgram = bin;
          platforms = builtins.attrNames sources;
          sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
        };
      }
      // lib.optionalAttrs (installCheck == null) {
        nativeInstallCheckInputs = [ versionCheckHook ];
        versionCheckProgram = "${placeholder "out"}/bin/${bin}";
        versionCheckProgramArg = "--version";
      }
      // lib.optionalAttrs (installCheck != null) {
        installCheckPhase = ''
          runHook preInstallCheck
          ${installCheck}
          runHook postInstallCheck
        '';
      }
    );

  fmt = mkCli {
    pname = "rsvelte-fmt";
    version = "0.7.11";
    srcBin = "rsvelte-fmt";
    sources = {
      x86_64-linux = {
        url = "https://registry.npmjs.org/@rsvelte/fmt-linux-x64-gnu/-/fmt-linux-x64-gnu-0.7.11.tgz";
        hash = "sha256-Xp1ytT0vT0sbPXhAEmJTQz/7rNQjIE3Nm8Y4HYatomk=";
      };
      aarch64-linux = {
        url = "https://registry.npmjs.org/@rsvelte/fmt-linux-arm64-gnu/-/fmt-linux-arm64-gnu-0.7.11.tgz";
        hash = "sha256-og0ojMFxG5qvua8MKySW5bj4U7PjIsbUoVHmPROZRmo=";
      };
      x86_64-darwin = {
        url = "https://registry.npmjs.org/@rsvelte/fmt-darwin-x64/-/fmt-darwin-x64-0.7.11.tgz";
        hash = "sha256-KxrTUgCQHPUMX/qx1pI3EYjk8vPBkROWUw7EhnVYQEw=";
      };
      aarch64-darwin = {
        url = "https://registry.npmjs.org/@rsvelte/fmt-darwin-arm64/-/fmt-darwin-arm64-0.7.11.tgz";
        hash = "sha256-ioBHvSVnBE+Kk/7O20AcPPKc8Z5eqx+IPYaWUmLbPW0=";
      };
    };
  };

  lint = mkCli {
    pname = "rsvelte-lint";
    version = "0.10.15";
    srcBin = "rsvelte-lint";
    sources = {
      x86_64-linux = {
        url = "https://registry.npmjs.org/@rsvelte/lint-linux-x64-gnu/-/lint-linux-x64-gnu-0.10.15.tgz";
        hash = "sha256-A9RddTC7DFiDSftpM72zFW+IMydYyPOHwkwHyaNNk1A=";
      };
      aarch64-linux = {
        url = "https://registry.npmjs.org/@rsvelte/lint-linux-arm64-gnu/-/lint-linux-arm64-gnu-0.10.15.tgz";
        hash = "sha256-A1tDtkCYYuE5jKxXhSxGL/Mz5sionJKTepWVb/Z1rs4=";
      };
      x86_64-darwin = {
        url = "https://registry.npmjs.org/@rsvelte/lint-darwin-x64/-/lint-darwin-x64-0.10.15.tgz";
        hash = "sha256-A8exOOAGIj45iZqiazqGMsdKThpbbMxLQ9VB2O4Dh3c=";
      };
      aarch64-darwin = {
        url = "https://registry.npmjs.org/@rsvelte/lint-darwin-arm64/-/lint-darwin-arm64-0.10.15.tgz";
        hash = "sha256-j6DP9tAYeOf/DVLN04rcGhsTN+EjNiLjz8zwXfaz9QE=";
      };
    };
  };

  check = mkCli {
    pname = "rsvelte-check";
    version = "0.5.18";
    # Upstream binary filename is `svelte-check`; install as `rsvelte-check`
    # to match the npm bin name and avoid colliding with JS svelte-check.
    srcBin = "svelte-check";
    bin = "rsvelte-check";
    installCheck = ''
      "$out/bin/rsvelte-check" --help | grep -q 'Type-check'
    '';
    sources = {
      x86_64-linux = {
        url = "https://registry.npmjs.org/@rsvelte/svelte-check-linux-x64-gnu/-/svelte-check-linux-x64-gnu-0.5.18.tgz";
        hash = "sha256-/16Wzun77+jeJIDm84yyxRkrhuqMFwa6uu+Wbv49eFA=";
      };
      aarch64-linux = {
        url = "https://registry.npmjs.org/@rsvelte/svelte-check-linux-arm64-gnu/-/svelte-check-linux-arm64-gnu-0.5.18.tgz";
        hash = "sha256-5/fg69u8BImxeiiVBl2KXCr4t8yaUVYaJHYTFTNM8Ms=";
      };
      x86_64-darwin = {
        url = "https://registry.npmjs.org/@rsvelte/svelte-check-darwin-x64/-/svelte-check-darwin-x64-0.5.18.tgz";
        hash = "sha256-v8amLSqsJYwdMF3dOnP76/u1aoIapLWR+U4HwmZNRmg=";
      };
      aarch64-darwin = {
        url = "https://registry.npmjs.org/@rsvelte/svelte-check-darwin-arm64/-/svelte-check-darwin-arm64-0.5.18.tgz";
        hash = "sha256-T3ThP3XCjvctT5kE2YCT+keDiIqq/UccWBvtGD4hvGE=";
      };
    };
  };
in
symlinkJoin {
  pname = "rsvelte";
  name = "rsvelte";
  paths = [
    fmt
    lint
    check
  ];

  passthru = {
    inherit fmt lint check;
  };

  meta = {
    description = "Rust-powered Svelte tooling CLIs (fmt, lint, check)";
    homepage = "https://github.com/baseballyama/rsvelte";
    license = lib.licenses.mit;
    # No single primary binary; apps.* expose each CLI.
    platforms = lib.unique (
      fmt.meta.platforms ++ lint.meta.platforms ++ check.meta.platforms
    );
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
