import 'push_permission_bridge_stub.dart'
    if (dart.library.js_util) 'push_permission_bridge_web.dart';

Future<String?> requestIOSPushPermissionFromJs() =>
    requestIOSPushPermissionFromJsImpl();
