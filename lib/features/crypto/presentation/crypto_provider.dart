import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/crypto_model.dart';
import '../data/crypto_repository.dart';

// 1. Proveedor global de Dio con la configuración de la API Key y Base URL
final dioProvider = Provider<Dio>((ref) {
  final baseUrl = dotenv.env['API_BASE_URL'] ?? 'https://pro-api.coinmarketcap.com/v1';
  final apiKey = dotenv.env['COINMARKETCAP_API_KEY'] ?? '';

  return Dio(
    BaseOptions(
      baseUrl: baseUrl,
      headers: {
        'X-CMC_PRO_API_KEY': apiKey,
        'Accept': 'application/json',
      },
    ),
  );
});

// 2. Proveedor del repositorio de Criptomonedas (Inyecta Dio desde dioProvider)
final cryptoRepositoryProvider = Provider<CryptoRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return CryptoRepository(dio);
});

// 3. Proveedor del estado asíncrono para el listado de criptomonedas
final cryptoListProvider = AsyncNotifierProvider<CryptoListNotifier, List<CryptoModel>>(() {
  return CryptoListNotifier();
});

class CryptoListNotifier extends AsyncNotifier<List<CryptoModel>> {
  @override
  Future<List<CryptoModel>> build() async {
    final repository = ref.watch(cryptoRepositoryProvider);
    return await repository.getTopCryptos();
  }

  /// Recarga los datos del mercado actualizando el estado de la UI
  Future<void> refreshCryptoList() async {
    state = const AsyncLoading();
    // AsyncValue.guard ejecuta el Future y mapea automáticamente el resultado a AsyncData o AsyncError
    state = await AsyncValue.guard(() async {
      final repository = ref.read(cryptoRepositoryProvider);
      return await repository.getTopCryptos();
    });
  }
}