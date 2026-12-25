# CAD import: native source

This directory contains the source of the runtime that turns CAD files into
triangles for conversions on the FabRapid site:

- `importer-xcaf.cpp` replaces the file with the same name in `occt-import-js`.
- `Dockerfile` gets the locked sources and runs the build.
- `README.md` is this file.

The same three files are public on the site that serves the runtime:

- https://3d-tools.fabrapid.com/wasm/third-party-notices/source/occt/importer-xcaf.cpp
- https://3d-tools.fabrapid.com/wasm/third-party-notices/source/occt/Dockerfile
- https://3d-tools.fabrapid.com/wasm/third-party-notices/source/occt/README.md

## What is different

`occt-import-js` 0.0.23 loses the color of a single face when the part belongs
to an assembly. It looks for the face by its place, and the assembly has moved
it. Our file asks Open CASCADE for the colors of all placed faces
(`XCAFPrs::CollectStyleSettings`) and uses them when the first search finds
nothing. Nothing else is different, and the functions stay the same.

Known limit: the color of one body in a part with several bodies, and the color
of a whole group, are still lost in an assembly.

On 2026-12-25 we compared the result for 277 STEP, IGES, and BREP files with the
npm package. Triangles, normals, names, and the tree were the same in all files.

## Locked inputs

- `occt-import-js`: `c2148e54b456b571238d35cac037d304053d64b2` (0.0.23)
- Open CASCADE Technology: `d2abb6d844231cb8f29be6894440874a4700e4a5`
- Emscripten image/toolchain: `emscripten/emsdk:3.1.69`

## Build

Build from this directory with Docker (the build downloads the two locked
upstream repositories):

```bash
docker build \
  --target artifacts \
  --file Dockerfile \
  --output type=local,dest=dist \
  .
```

The result is `dist/occt-import-js.js` and `dist/occt-import-js.wasm`. The site
loads them as `/wasm/occt/occt-import-js.js` and `/wasm/occt/occt-import-js.wasm`.
To use your own build, replace both files together.

FabRapid publishes only files with the recorded checksums. When the runtime
changes, the published source must change too, or a test fails.

The current files come from the steps of the `Dockerfile`, run without Docker on
Linux x64 with a fresh emsdk 3.1.69. Do not link with `-Os` or `-Oz`. The file
becomes smaller, but conversions then take 17 to 76 % longer.

Two runs of these steps gave files that differ in size by 0.2 %. So do not
expect the same checksum, and compare the results for real files instead.

## Licensing and source availability

`occt-import-js` and our change are under LGPL 2.1. Open CASCADE Technology is
under LGPL 2.1 with the Open CASCADE exception 1.0. The license texts are listed
at https://3d-tools.fabrapid.com/wasm/third-party-notices/index.html. The
upstream source is available from the pinned commits in the Dockerfile:

- https://github.com/kovacsv/occt-import-js/tree/c2148e54b456b571238d35cac037d304053d64b2
- https://github.com/Open-Cascade-SAS/OCCT/tree/d2abb6d844231cb8f29be6894440874a4700e4a5
