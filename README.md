# Experimental macOS porting utilities

Unofficial research utilities developed while investigating a native macOS port
of Yandere Simulator. This repository contains only separately written build,
runtime compatibility and shader-generation helpers. It contains no game build,
recovered game source, assets, original DLLs, editor binaries, logs or saves.
It is not an official release and is not endorsed by the game developer.

## Scope

- MacPortBuild.cs: Unity editor build entry point (Mono, Metal, macOS).
- MacPortRuntime.cs: writable user-data directory and temporary bypass for
  screen-space effects whose original shaders have not been restored.
- repair_ngui_shaders.py: generates basic UI shader replacements in a local
  recovered project, preserving backups.
- build_macos_unity62.sh: invokes a locally installed matching Unity editor.
- install_macos.sh: checks and installs a separately distributed macOS preview archive.

The build utilities require an already prepared local Unity project. The local
game project, other compatibility edits, dependencies and matching editor are
excluded. The shader script expects
recovery-unity62/ExportedProject and the build script expects Unity 6000.2.8f1
under tools/unity-6000.2.8f1 (or UNITY_EDITOR set to its executable).
Only use these tools with material you are entitled to process. No rights to
redistribute the game or third-party assets are granted by this repository.
No blanket open-source license has been assigned to the original game.

## macOS preview status

The local port targets macOS 12 or later and includes arm64 and x86_64 binaries.
The release build reached the main menu on Apple M4 with Metal. Earlier
development builds also loaded home and school in both 2026 and 1989 modes.
Intel gameplay and full campaigns are pending verification. Some shaders are
approximations and the optional Windows YouTube integration is disabled.

The official game download is available from [Yandere Simulator](https://yanderesimulator.com/download/).

## Install a macOS preview from Terminal

Use the matching macOS archive and `SHA256SUMS.txt` from a macOS preview
release. If the archive is split, download every part to the same folder as
`install_macos.sh`, then run this command in that folder.

```sh
bash install_macos.sh
```

To download and install the archive in one step, run the installer with
the release's HTTPS asset URL up to and including its tag. For example,
replace `OWNER`, `REPOSITORY` and `TAG` below with the actual values.

```sh
bash scripts/install_macos.sh https://github.com/OWNER/REPOSITORY/releases/download/TAG
```

The installer needs macOS 12 or later. It verifies SHA-256 checksums and the
app's code signature before installing to `/Applications` or, when that
folder is not writable, `~/Applications`. It prints the command to open the
installed app. Move an existing installation elsewhere before running it.
The installer requires a macOS preview archive. The official Windows
download cannot be used as its input.

The current local preview is signed ad hoc. Gatekeeper may block an
internet-downloaded build until it is signed with Developer ID and
notarized by Apple.
