import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../models/app_state.dart';
import '../../models/user_model.dart';
import '../../utils/local_storage_bridge.dart';
import '../../utils/push_permission_bridge.dart';
import '../layout/main_layout.dart';

class UserSelectView extends StatelessWidget {
  const UserSelectView({super.key});

  Future<String> _getOrCreateDeviceId() async {
    if (!kIsWeb) return 'device_default';

    var deviceId = getLocalStorageItem('device_id');
    if (deviceId == null || deviceId.isEmpty) {
      deviceId = 'device_${DateTime.now().millisecondsSinceEpoch}';
      setLocalStorageItem('device_id', deviceId);
    }
    return deviceId;
  }

  Future<void> _requestPushPermission(BuildContext context) async {
    if (!kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('웹에서만 알림 허용 버튼을 사용할 수 있어요.')),
      );
      return;
    }

    try {
      final token = await requestIOSPushPermissionFromJs();

      if (token == null || token.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('알림 권한이 거부되었거나 토큰을 받지 못했어요.')),
        );
        return;
      }

      final deviceId = await _getOrCreateDeviceId();
      await FirebaseFirestore.instance.collection('fcm_tokens').doc(deviceId).set({
        'token': token,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('알림 허용이 완료되었어요.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('알림 설정 실패: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('들엔봄',
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.w500, color: AppColors.sage, letterSpacing: 2)),
            const SizedBox(height: 8),
            const Text('우리 가족 공간',
                style: TextStyle(fontSize: 14, color: AppColors.textHint)),
            const SizedBox(height: 60),
            const Text('나는 누구인가요?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textDark)),
            const SizedBox(height: 24),
            ...UserId.values.map((id) {
              final user = UserModel.get(id);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onTap: () {
                    context.read<AppState>().setUser(id);
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const MainLayout()),
                    );
                  },
                  child: Container(
                    width: 260,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border, width: 1.5),
                      boxShadow: const [
                        BoxShadow(color: Color(0x12503C28), blurRadius: 12, offset: Offset(0, 2)),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(color: user.color, shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: Text(user.initial,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                        ),
                        const SizedBox(width: 16),
                        Text('${user.emoji} ${user.name}',
                            style: const TextStyle(fontSize: 16, color: AppColors.textDark)),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _requestPushPermission(context),
              child: const Text('알림 허용하기'),
            ),
          ],
        ),
      ),
    );
  }
}
