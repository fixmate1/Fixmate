import 'package:permission_handler/permission_handler.dart';

/// Just-in-Time 권한 요청 원칙:
/// - 카메라/갤러리: '사진 첨부' or 'QR 스캔' 버튼 클릭 즉시 요청
/// - 푸시(FCM): 앱 내 "알림 받기" 토글에서 선택 동의한 유저에게만 OS 팝업 호출
class PermissionService {
  Future<bool> requestCameraForQrScan() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<bool> requestGalleryForAttachment() async {
    final status = await Permission.photos.request();
    return status.isGranted;
  }

  /// 사용자가 앱 내 알림 설정에서 '동의'를 선택한 경우에만 호출
  Future<bool> requestPushNotification() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }
}
