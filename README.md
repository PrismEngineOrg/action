# PrismEngine build action

The action installs Rust and `prismengine-cli`, runs `prism build <platform>`,
and uploads the result from `dist/<platform>` as a GitHub Actions artifact.
Platform names are lower-case:

```yaml
steps:
  - uses: actions/checkout@v4
  - uses: PrismEngineOrg/action@master
    with:
      platform: 3ds
```

The workflow at `.github/workflows/build.yml` builds desktop three times, on
Windows, Linux, and macOS. Android runs on Ubuntu, iOS runs on macOS, and the
Nintendo targets run in DevkitPro's matching Linux toolchain images. It uploads
one artifact per platform and host; desktop artifacts are named separately for
each operating system. Since this repository is an engine template, the
workflow waits until a game source exists under `src/` or `sandbox/` before
starting the build matrix.

The Desktop backend already has native SDL3 setup for all three desktop hosts:
prebuilt SDL3 development packages on Windows and SDL3 found or built from
source on Linux and macOS. The Windows workflow initializes the MSVC compiler
environment before invoking the CLI. iOS and macOS jobs use macOS runners.

The action also supports standalone DevkitPro installation on Windows/MSYS2,
Linux, and macOS. The automated Nintendo jobs use the official DevkitPro
containers, which already contain the required toolchains.
