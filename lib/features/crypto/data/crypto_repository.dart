import 'dart:convert'; // Importante: añade este import para usar jsonEncode / JsonEncoder
import 'package:dio/dio.dart';
import 'crypto_model.dart';

class CryptoRepository {
  final Dio _dio;

  CryptoRepository(this._dio);

  Future<List<CryptoModel>> getTopCryptos({int limit = 200}) async {
    try {
      final response = await _dio.get(
        '/cryptocurrency/listings/latest',
        queryParameters: {'limit': limit.toString()},
      );

      // ─────────────────────────────────────────────────────────────────
      // 🔍 IMPRIMIR EL JSON COMPLETO EN LA TERMINAL
      // ─────────────────────────────────────────────────────────────────
      const encoder = JsonEncoder.withIndent('  ');
      final String prettyJson = encoder.convert(response.data);

      print('════════════════ RESPUESTA REAL DE LA API ════════════════');
      print(prettyJson);
      print('═════════════════════════════════════════════════════════');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'];
        return data
            .map((json) => CryptoModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(
          'Error del servidor CMC: Código ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data?['status']?['error_message'] ??
          e.message ??
          'Error de conexión a la red';
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('Ocurrió un error inesperado al parsear el listado: $e');
    }
  }
}
