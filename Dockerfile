FROM emscripten/emsdk:3.1.69

ARG OCCT_IMPORT_JS_COMMIT=c2148e54b456b571238d35cac037d304053d64b2
ARG OCCT_COMMIT=d2abb6d844231cb8f29be6894440874a4700e4a5

WORKDIR /src

RUN git clone https://github.com/kovacsv/occt-import-js.git /src \
  && git -C /src checkout --detach "${OCCT_IMPORT_JS_COMMIT}" \
  && rm -rf /src/occt \
  && git clone https://github.com/Open-Cascade-SAS/OCCT.git /src/occt \
  && git -C /src/occt checkout --detach "${OCCT_COMMIT}"

COPY importer-xcaf.cpp /src/occt-import-js/src/importer-xcaf.cpp

RUN emcmake cmake -S /src -B /build/wasm \
      -DEMSCRIPTEN=1 \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_MAKE_PROGRAM="$(command -v make)" \
  && cmake --build /build/wasm --parallel "$(nproc)"

FROM scratch AS artifacts
COPY --from=0 /build/wasm/Release/occt-import-js.js /occt-import-js.js
COPY --from=0 /build/wasm/Release/occt-import-js.wasm /occt-import-js.wasm
