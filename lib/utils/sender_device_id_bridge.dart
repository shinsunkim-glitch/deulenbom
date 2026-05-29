import 'sender_device_id_bridge_stub.dart'
    if (dart.library.js_interop) 'sender_device_id_bridge_web.dart';

String? getSenderDeviceIdForNotification() =>
    getSenderDeviceIdForNotificationImpl();
