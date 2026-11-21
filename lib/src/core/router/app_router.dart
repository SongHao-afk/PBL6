import 'package:flutter/material.dart';
import '../../module/phishing/domain/entity/prediction_result.dart';
import '../../module/phishing/presentation/pages/scan_result_page.dart';

abstract final class AppRouter {
  static Route<void> result(
    PredictionResult result,
    ScanType type, {
    String? notice,
  }) => MaterialPageRoute<void>(
    settings: const RouteSettings(name: '/result'),
    builder: (_) => ScanResultPage(result: result, type: type, notice: notice),
  );
}
