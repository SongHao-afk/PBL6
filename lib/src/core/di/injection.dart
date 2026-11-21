import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../config/settings_store.dart';
import '../config/settings_cubit.dart';
import '../network/dio_client.dart';
import '../../module/phishing/cubit/scan_cubit.dart';
import '../../module/phishing/cubit/history_cubit.dart';
import '../../module/phishing/cubit/server_status_cubit.dart';
import '../../module/phishing/data/api/phishing_api.dart';
import '../../module/phishing/data/datasource/phishing_remote_data_source.dart';
import '../../module/phishing/data/datasource/phishing_local_data_source.dart';
import '../../module/phishing/data/repository/phishing_repository_impl.dart';
import '../../module/phishing/data/repository/scan_history_repository_impl.dart';
import '../../module/phishing/domain/repository/phishing_repository.dart';
import '../../module/phishing/domain/repository/scan_history_repository.dart';
import '../../module/phishing/domain/usecase/scan_usecases.dart';
import '../../module/phishing/domain/usecase/history_usecases.dart';

final locator = GetIt.instance;

Future<void> configureDependencies() async {
  await AppConfig.load();
  final preferences = await SharedPreferences.getInstance();
  var baseUrl = AppConfig.baseUrl;
  // The address entered on this device wins over the bundled default.
  try {
    final saved = preferences.getString('upig.server');
    if (saved != null) baseUrl = AppConfig.validateBaseUrl(saved);
  } on FormatException {
    /* Ignore obsolete/invalid saved configuration and use the env default. */
  }
  // Fail before runApp so main's configuration error screen can handle it.
  baseUrl = AppConfig.validateBaseUrl(baseUrl);
  locator.registerSingleton<SharedPreferences>(preferences);
  locator.registerLazySingleton<Dio>(
    () => createDio(baseUrl),
    dispose: (dio) => dio.close(force: true),
  );
  locator.registerLazySingleton<SettingsStore>(
    () => SettingsStore(locator(), locator()),
  );
  locator.registerLazySingleton<PhishingApi>(() => PhishingApi(locator()));
  locator.registerLazySingleton<PhishingRemoteDataSource>(
    () => PhishingRemoteDataSource(locator()),
  );
  locator.registerLazySingleton<PhishingLocalDataSource>(
    () => PhishingLocalDataSource(locator()),
  );
  locator.registerLazySingleton<PhishingRepository>(
    () => PhishingRepositoryImpl(locator()),
  );
  locator.registerLazySingleton<ScanHistoryRepository>(
    () => ScanHistoryRepositoryImpl(locator()),
  );
  locator.registerLazySingleton(() => StartScanUseCase(locator()));
  locator.registerLazySingleton(() => GetScanStatusUseCase(locator()));
  locator.registerLazySingleton(() => CheckServerHealthUseCase(locator()));
  locator.registerLazySingleton(() => GetModelInfoUseCase(locator()));
  locator.registerLazySingleton(() => GetScanHistoryUseCase(locator()));
  locator.registerLazySingleton(() => SaveScanHistoryUseCase(locator()));
  locator.registerLazySingleton(() => DeleteScanHistoryUseCase(locator()));
  locator.registerFactory(
    () => ScanCubit(
      start: locator(),
      status: locator(),
      save: locator(),
      pollInterval: AppConfig.pollInterval,
      totalTimeout: AppConfig.scanTimeout,
    ),
  );
  locator.registerFactory(() => HistoryCubit(locator(), locator()));
  locator.registerFactory(() => ServerStatusCubit(locator(), locator()));
  locator.registerFactory(() => SettingsCubit(locator()));
}
