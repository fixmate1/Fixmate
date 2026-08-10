class PcProfile {
  final String pcId;
  final String userId;
  final String? cpuModel;
  final String? ramCapacity;
  final String? gpuModel;
  final String? storageInfo;
  final DateTime registeredAt;

  PcProfile({
    required this.pcId,
    required this.userId,
    this.cpuModel,
    this.ramCapacity,
    this.gpuModel,
    this.storageInfo,
    required this.registeredAt,
  });

  factory PcProfile.fromJson(Map<String, dynamic> json) => PcProfile(
        pcId: json['pc_id'] as String,
        userId: json['user_id'] as String,
        cpuModel: json['cpu_model'] as String?,
        ramCapacity: json['ram_capacity'] as String?,
        gpuModel: json['gpu_model'] as String?,
        storageInfo: json['storage_info'] as String?,
        registeredAt: DateTime.parse(json['registered_at'] as String),
      );

  /// QR 스캔으로 얻은 raw text(JSON 문자열)를 파싱해서 생성
  /// 예: {"cpu":"i5-12400F","ram":"16GB","gpu":"RTX3060","storage":"512GB"}
  factory PcProfile.fromQrPayload(String userId, Map<String, dynamic> qr) {
    return PcProfile(
      pcId: '', // insert 시 서버에서 생성
      userId: userId,
      cpuModel: qr['cpu'] as String?,
      ramCapacity: qr['ram'] as String?,
      gpuModel: qr['gpu'] as String?,
      storageInfo: qr['storage'] as String?,
      registeredAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toInsertJson() => {
        'user_id': userId,
        'cpu_model': cpuModel,
        'ram_capacity': ramCapacity,
        'gpu_model': gpuModel,
        'storage_info': storageInfo,
      };
}
