import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../../constants/constants/constants.dart';
import '../../constants/di/dependency_injection.dart';
import '../../constants/env/env_constants.dart';
import '../error_handler/response_code.dart';
import '../resources/manager_strings.dart';
import '../routes/routes.dart';
import '../service/env_service.dart';
import '../service/session_reset_service.dart';
import '../storage/local/app_settings_prefs.dart';
import '../util/app_snack_bar.dart';

class DioFactory {
  final AppSettingsPrefs _appPreferences = instance<AppSettingsPrefs>();
  static bool _isHandlingExpiredSession = false;

  Future<Dio> getDio() async {
    Dio dio = Dio();
    final token = _appPreferences.getToken();
    Map<String, String> headers = {
      Constants.accept: Constants.applicationJson,
      Constants.contentType: Constants.applicationJson,
      if (token.isNotEmpty) Constants.authorization: getAuthorization(token),
    };

    final apiUrl = EnvService.getString(
      key: EnvConstants.apiUrl,
    );
    assert(
      apiUrl.isNotEmpty,
      'apiUrl is empty — check .env / Codemagic ENV_FILE',
    );
    if (kDebugMode && apiUrl.isEmpty) {
      debugPrint('ERROR: apiUrl is empty. Login and API calls will fail.');
    }

    dio.options = BaseOptions(
      baseUrl: apiUrl,
      headers: headers,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(
        seconds: Constants.receiveTimeOutDuration,
      ),
      sendTimeout: const Duration(
        seconds: Constants.sendTimeOutDuration,
      ),
    );

    InterceptorsWrapper authInterceptor = InterceptorsWrapper(
      onRequest:
          (RequestOptions options, RequestInterceptorHandler handler) async {
        final requestToken = _appPreferences.getToken();
        if (requestToken.isNotEmpty) {
          options.headers[Constants.authorization] =
              getAuthorization(requestToken);
        } else {
          options.headers.remove(Constants.authorization);
        }
        return handler.next(options);
      },
      onError: (DioException error, ErrorInterceptorHandler handler) async {
        if (error.response?.statusCode == ResponseCode.unAuthorized &&
            _appPreferences.getToken().isNotEmpty) {
          await _handleExpiredSession();
        }
        return handler.next(error);
      },
    );
    dio.interceptors.add(authInterceptor);

    InterceptorsWrapper languageInterceptor = InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        options.headers[Constants.acceptLanguage] = _appPreferences.getLocale();
        return handler.next(options);
      },
    );
    dio.interceptors.add(languageInterceptor);

    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException error, ErrorInterceptorHandler handler) async {
          final retried = error.requestOptions.extra['khayati_retried'] == true;
          final isTransient = error.type == DioExceptionType.connectionError ||
              error.type == DioExceptionType.connectionTimeout;
          if (!retried && isTransient) {
            error.requestOptions.extra['khayati_retried'] = true;
            try {
              await Future<void>.delayed(const Duration(milliseconds: 350));
              final response = await dio.fetch(error.requestOptions);
              return handler.resolve(response);
            } catch (_) {
              return handler.next(error);
            }
          }
          return handler.next(error);
        },
      ),
    );

    if (!kReleaseMode) {
      dio.interceptors.add(
        PrettyDioLogger(
          requestBody: true,
          requestHeader: true,
          responseBody: true,
          responseHeader: true,
        ),
      );
    }
    return dio;
  }

  String getAuthorization(String token) {
    return '${Constants.bearer} $token';
  }

  Future<void> _handleExpiredSession() async {
    if (_isHandlingExpiredSession) return;
    _isHandlingExpiredSession = true;

    await clearLocalAuthArtifacts();

    if (Get.currentRoute != Routes.loginScreen) {
      AppSnackbar.warning(ManagerStrings.sessionFinished);
      Get.offAllNamed(Routes.loginScreen);
    }
    resetSessionControllers();

    _isHandlingExpiredSession = false;
  }
}
