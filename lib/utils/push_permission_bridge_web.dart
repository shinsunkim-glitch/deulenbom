import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('window.requestIOSPushPermission')
external JSPromise<JSString>? _requestIOSPushPermissionJS();

Future<String?> requestIOSPushPermissionFromJsImpl() async {
  try {
    final jsPromise = _requestIOSPushPermissionJS();
    if (jsPromise == null) return null;
    final jsResult = await jsPromise.toDart;
    return jsResult.toDart;
  } catch (e) {
    return null;
  }
}
