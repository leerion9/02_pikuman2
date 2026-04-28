// assets/data/level_design.csv를 로드해 LevelConfig 리스트를 캐시하고, 레벨 번호로 조회하는 파일입니다.

import 'package:flutter/services.dart';

/// 레벨별 퍼즐 난이도 설정 데이터 모델
///
/// CSV 형식: level,allowed_operations,number_blanks,number_range
/// 예) 1,+,1,1~9
class LevelConfig {
  const LevelConfig({
    required this.level,
    required this.allowedOperations,
    required this.numberBlanks,
    required this.minValue,
    required this.maxValue,
  });

  /// 레벨 번호 (1~200)
  final int level;

  /// 이 레벨에서 사용할 수 있는 연산자 목록 (예: ['+', '-', '×', '÷'])
  final List<String> allowedOperations;

  /// 이 레벨에서 빈칸으로 만들 숫자 셀 수
  final int numberBlanks;

  /// 숫자 범위 최솟값 (항상 1 이상)
  final int minValue;

  /// 숫자 범위 최댓값
  final int maxValue;
}

/// CSV 로드 후 캐시된 레벨 설정 목록. [loadLevelDesignsFromAsset] 호출 전에는 null.
List<LevelConfig>? _cache;

/// CSV 파일을 앱 에셋에서 읽어 파싱한 뒤 캐시합니다.
/// main() 에서 runApp 전에 한 번 호출합니다.
Future<void> loadLevelDesignsFromAsset() async {
  final String csv;
  try {
    csv = await rootBundle.loadString('assets/data/level_design.csv');
  } catch (e) {
    throw Exception('level_design.csv 로드 실패: $e');
  }
  _cache = _parseCsv(csv);
}

List<LevelConfig> _parseCsv(String csv) {
  final lines = csv
      .split('\n')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  if (lines.isEmpty) return [];

  // 첫 줄은 헤더: level,allowed_operations,number_blanks,number_range
  final result = <LevelConfig>[];
  for (var i = 1; i < lines.length; i++) {
    final cols = lines[i].split(',');
    if (cols.length < 4) continue;

    final level = int.tryParse(cols[0].trim()) ?? i;
    final ops = _parseOperations(cols[1].trim());
    final blanks = int.tryParse(cols[2].trim()) ?? 1;
    final range = _parseRange(cols[3].trim());

    result.add(LevelConfig(
      level: level,
      allowedOperations: ops,
      numberBlanks: blanks,
      minValue: range.$1,
      maxValue: range.$2,
    ));
  }
  return result;
}

/// "+-*/" 형식의 연산자 문자열을 ['+', '-', '×', '÷'] 리스트로 변환
List<String> _parseOperations(String raw) {
  final result = <String>[];
  for (int i = 0; i < raw.length; i++) {
    switch (raw[i]) {
      case '+':
        result.add('+');
      case '-':
        result.add('-');
      case '*':
        result.add('×');
      case '/':
        result.add('÷');
    }
  }
  return result.isEmpty ? ['+'] : result;
}

/// "1~9" 형식의 숫자 범위를 (최솟값, 최댓값) 튜플로 변환
(int, int) _parseRange(String raw) {
  final parts = raw.split('~');
  if (parts.length < 2) return (1, 9);
  final min = int.tryParse(parts[0].trim()) ?? 1;
  final max = int.tryParse(parts[1].trim()) ?? 9;
  return (min.clamp(1, 999), max.clamp(1, 999));
}

/// 레벨 번호로 설정 정보를 반환합니다.
/// [loadLevelDesignsFromAsset] 후에만 사용 가능합니다.
/// 레벨이 없으면 null 반환.
LevelConfig? getLevelConfig(int level) {
  final list = _cache;
  if (list == null) return null;
  for (final cfg in list) {
    if (cfg.level == level) return cfg;
  }
  return null;
}
