# imgui-prebuilt

Static and shared [Dear ImGui v1.93.1](https://github.com/ocornut/imgui/tree/v1.93.1)
libraries for Windows, Linux and macOS. Each library contains the non-docking
core, demo, official SDL3 platform backend and official SDL_GPU renderer
(`imgui_impl_sdlgpu3`). All use the upstream C++ interface and default
`imconfig.h`. Bindings must match the C++ ABI and header version.

## Download and link

1. Download the [ImGui release](https://github.com/just-lsh/imgui-prebuilt/releases)
   for your target and the matching [SDL-3.4.20-r1](https://github.com/just-lsh/sdl3-prebuilt/releases/tag/SDL-3.4.20-r1)
   archive. Each archive has a separate `.sha256` file.
2. Extract both archives to the same directory. They share a top-level
   `<target>/` directory. SDL binaries are supplied by the SDL archive.
3. Add `<target>/include` to the include path. Include `imgui.h`,
   `backends/imgui_impl_sdl3.h` and `backends/imgui_impl_sdlgpu3.h`.
   Link the matching libraries from `<target>/lib`.

| Platform | Static ImGui | Shared ImGui | SDL runtime for shared builds |
| --- | --- | --- | --- |
| Windows | `imgui-static.lib` | `imgui.lib` and `bin/imgui.dll` | `bin/SDL3.dll` |
| Linux | `libimgui-static.a` | `libimgui.so` | `libSDL3.so.0` |
| macOS | `libimgui-static.a` | `libimgui.dylib` | `libSDL3.0.dylib` |

For shared builds, link your SDL calls against the same shared SDL. Keep both
runtime libraries together, next to the executable on Windows or on the
executable's runtime search path on Linux and macOS. C++ consumers of the
Windows DLL should define `IMGUI_API` as `__declspec(dllimport)` before
including the headers. The backend declarations inherit it.

For static builds, link ImGui before SDL and its system dependencies. The
SDL archive provides a CMake target `SDL3::SDL3-static` with the platform
link flags. Linux applications linking the non-PIC SDL static archive may
need `-no-pie`. Use a C++ linker or supply the target's C++ runtime.

Each ImGui archive records both source versions and commits in
`manifest/imgui.txt`. Retain the notices under `licenses/` when distributing
the libraries.

## Build locally

Install Git, CMake 3.24 or newer, Ninja and a C++ compiler. Initialize the
submodule, then run the script matching your target. The build downloads
the corresponding SDL release and checks the SHA-256 pinned in
[cmake/sdl.cmake](cmake/sdl.cmake).

```sh
git submodule update --init --depth 1
./build-x86_64-linux-gnu.sh
cmake -DTARGET=x86_64-linux-gnu -P cmake/package.cmake
```

| Target | Build environment |
| --- | --- |
| `x86_64-windows-msvc` | x64 MSVC developer prompt, static CRT (`/MT`) |
| `aarch64-windows-msvc` | x64 to ARM64 MSVC cross tools, static CRT (`/MT`) |
| `x86_64-linux-gnu` | Steam Linux Runtime 3.0 (sniper) SDK, x64 |
| `aarch64-linux-gnu` | Steam Linux Runtime 3.0 (sniper) SDK, ARM64 |
| `aarch64-macos` | Apple Clang, deployment target 11.0 |
| `x86_64-macos` | Apple Clang, deployment target 11.0, Rosetta 2 for tests on Apple Silicon |

On Windows run `build-<target>.cmd` from the appropriate developer prompt.
Linux CI targets glibc 2.31. Local Linux builds may require the host's newer
runtime. macOS builds require Xcode command line tools and Ninja.

The scripts build Release binaries in `build/<target>/` and install them to
`stage/<target>/imgui/`. Each link mode has a smoke test that checks the ABI,
creates a dummy SDL window, queries the GPU backend state and generates demo
draw data without a GPU. Windows ARM64 only compiles and links the tests.
Packaging writes a ZIP on Windows or a tar.gz on Unix and a SHA-256 checksum
to `dist/`.

## CI and releases

Pull requests and manual runs build all six targets. CI uses
[sccache with Cloudflare R2](https://github.com/mozilla/sccache/blob/main/docs/S3.md#r2)
with repository variable `R2_BUCKET` and secrets `R2_ENDPOINT` (HTTPS),
`R2_ACCESS_KEY_ID` and `R2_SECRET_ACCESS_KEY`. The `imgui-prebuilt/` key
prefix separates the cache from SDL in the same bucket. Runs without the
settings build uncached.

To upgrade, check out the upstream tag in `imgui/source` and record the
submodule change. When changing SDL, update the release and all six hashes
in [cmake/sdl.cmake](cmake/sdl.cmake). After CI passes, push a tag matching
`imgui-<version>-r<n>`, for example `imgui-1.93.1-r1`. Increment the revision
for changes to packaging or dependencies at the same ImGui version.
The workflow checks the version against `imgui.h`, rebuilds every target
and publishes `<tag>-<target>.zip` or `.tar.gz` with checksums.

The build scripts use the [MIT license](LICENSE). Dear ImGui has its
[own MIT license](https://github.com/ocornut/imgui/blob/v1.93.1/LICENSE.txt).
The archives include the [embedded font and stb notices](imgui/THIRD-PARTY.txt)
and the SDL zlib license.
