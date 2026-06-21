import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../constants/app_constants.dart';
import '../routes/app_routes.dart';
import '../../shared/widgets/no_internet_dialog.dart';

/// Singleton Dio client with interceptors, timeouts, and base URL configured.
class DioClient {
  DioClient._();
  static final DioClient _instance = DioClient._();
  factory DioClient() => _instance;

  late final Dio _dio;
  bool _initialized = false;
  DateTime? _lastErrorTime;
  bool _wasOffline = false;

  /// Call once during app startup (inside service locator).
  void initialize() {
    if (_initialized) return;
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout:
            Duration(milliseconds: AppConstants.connectTimeout),
        receiveTimeout:
            Duration(milliseconds: AppConstants.receiveTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    _addInterceptors();
    _initialized = true;
  }

  Dio get dio {
    assert(_initialized, 'DioClient must be initialized before use.');
    return _dio;
  }

  void _addInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (_wasOffline) {
            _wasOffline = false;
            _verifyFirebaseUser();
          }
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          final isNetworkError = e.type == DioExceptionType.connectionError ||
              e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout;

          if (isNetworkError) {
            _wasOffline = true;
            final now = DateTime.now();
            if (_lastErrorTime == null ||
                now.difference(_lastErrorTime!).inSeconds > 3) {
              _lastErrorTime = now;
              final context = AppRoutes.navigatorKey.currentState?.context;
              if (context != null) {
                NoInternetDialog.show(context);
              }
            }
          }

          return handler.next(e);
        },
      ),
    );


  }

  void _verifyFirebaseUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await user.reload();
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-not-found' || e.code == 'user-disabled') {
          await FirebaseAuth.instance.signOut();
        }
      } catch (_) {
        // Ignore other network errors here
      }
    }
  }
}
