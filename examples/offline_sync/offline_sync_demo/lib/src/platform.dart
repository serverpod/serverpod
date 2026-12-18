/// Where replica databases live and who the default demo users are, which
/// differ between native platforms and the browser.
library;

export 'platform_io.dart' if (dart.library.js_interop) 'platform_web.dart';
