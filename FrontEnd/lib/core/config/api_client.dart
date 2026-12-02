import 'package:dio/dio.dart';
import '../token_storage.dart';

class ApiClient {
  /// Alamat backend. Bawaan: server lokal di laptop (uji coba satu jaringan).
  /// Setelah backend di-deploy, isi saat build tanpa mengubah kode:
  ///   flutter build apk --release --dart-define=API_URL=https://domain-anda/api/v1
  /// Emulator Android: --dart-define=API_URL=http://10.0.2.2:8081/api/v1
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.249.161.127:8081/api/v1',
  );

  static final Dio dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
  ))
    ..interceptors.add(InterceptorsWrapper(onRequest: (o, h) async {
      final t = await TokenStorage.read();
      if (t != null) o.headers['Authorization'] = 'Bearer $t';
      h.next(o);
    }));
}