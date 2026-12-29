# Single-page apps and Flutter web

Reference for the [Serverpod Web Server](../SKILL.md) skill.

## Single-page apps (SPA)

`SpaRoute` serves a directory with fallback to `index.html` for client-side routing:

```dart
pod.webServer.addRoute(
  SpaRoute(
    Directory('web/app'),
    fallback: File('web/app/index.html'),
    cacheControlFactory: StaticRoute.publicImmutable(maxAge: const Duration(minutes: 5)),
  ),
  '/app',  // Or omit for root
);
```

Serves static files when they exist; falls back to index.html for unmatched paths so client-side routing (React Router, Vue Router, etc.) works.

### Default caching

- **The fallback file answering a client side route**: always served without a `Cache-Control` header, so a deploy never leaves a stale app shell cached.
- **All other files**: served without a `Cache-Control` header, leaving caching to the browser.

Set `SERVERPOD_WEB_SERVER_SPA_CACHE_CONTROL` to serve the files in the directory with a given header, or pass `cacheControlFactory` to take precedence over it. Neither applies to the fallback file. `SERVERPOD_WEB_SERVER_STATIC_CACHE_CONTROL` does not apply to `SpaRoute`.

For custom fallback logic, use `FallbackMiddleware` directly:

```dart
pod.webServer.addMiddleware(
  FallbackMiddleware(
    fallback: StaticRoute.file(File('web/app/index.html')),
    on: (response) => response.statusCode == 404,
  ),
);
pod.webServer.addRoute(StaticRoute.directory(Directory('web/app')), '/');
```

## Flutter web apps

`FlutterRoute` serves Flutter web builds with SPA fallback and smart caching:

```dart
final appDir = Directory('web/app');
if (appDir.existsSync()) {
  pod.webServer.addRoute(
    FlutterRoute(
      appDir,
      enableWasmHeaders: false,
    ),
  );
}
```

Build: `cd my_project_flutter && flutter build web --base-href /app/ -o ../my_project_server/web/app`.

Generated projects set `enableWasmHeaders: false` on the `FlutterRoute` because
the default build is non-WASM. To opt into Flutter WASM, add `--wasm` to the
build command and remove the `enableWasmHeaders: false` line.

Up to Flutter 3.50, only Chromium-based browsers get the WASM build by default,
even with `--wasm`. To also use it in Safari 26.2 and later, add
`web/flutter_bootstrap.js` to the Flutter app and build again:

```js
{{flutter_js}}
{{flutter_build_config}}

// Checks for JS string builtins, which Safari supports since version 26.2.
const hasJsStringBuiltins = !WebAssembly.validate(
  new Uint8Array([
    0, 97, 115, 109, 1, 0, 0, 0, 1, 4, 1, 96, 0, 0, 2, 23, 1, 14, 119, 97, 115,
    109, 58, 106, 115, 45, 115, 116, 114, 105, 110, 103, 4, 99, 97, 115, 116, 0,
    0,
  ]),
  { builtins: ['js-string'] },
);

_flutter.loader.load({
  config: { wasmAllowList: { webkit: hasJsStringBuiltins } },
});
```

Don't set `webkit: true` without the check: Flutter 3.47 and earlier would then
also run WASM in older Safari versions, where it can crash. Flutter turns WASM
on in Safari by default from the 3.52 beta, so the file is not needed there.

### Default caching

- **All files**: served with `private, no-cache` by default, so browsers revalidate with ETags and avoid stale Flutter assets after rebuilds.

Override with `cacheControlFactory` when using cache-busted assets.

### WASM headers

`FlutterRoute` automatically adds `Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy: require-corp` for `SharedArrayBuffer` support. If using `SpaRoute` instead, add `WasmHeadersMiddleware` manually:

```dart
pod.webServer.addMiddleware(const WasmHeadersMiddleware());
```

Both `SpaRoute` and `FlutterRoute` support `host`, cache-busting, and sub-path mounting.
