import 'package:flutter/foundation.dart';

abstract final class ApiConfig {
  // 실제 휴대폰에서는 --dart-define=API_BASE_URL=http://PC_IP:8080 로 지정합니다.
  static String get baseUrl {
    const configured = String.fromEnvironment('API_BASE_URL');
    if (configured.isNotEmpty) return configured;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  // 지점 목록 API가 없으므로 조회할 지점 ID만 실행 설정으로 받습니다.
  static List<int> get branchIds => const String.fromEnvironment(
    'BRANCH_IDS',
    defaultValue: '1,2,3',
  ).split(',').map((value) => int.parse(value.trim())).toSet().toList();
}
