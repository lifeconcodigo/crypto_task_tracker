import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:crypto_task_tracker/features/crypto/data/crypto_model.dart';
import 'package:crypto_task_tracker/features/crypto/data/crypto_repository.dart';
import 'package:crypto_task_tracker/features/crypto/presentation/crypto_provider.dart';

class MockCryptoRepository extends Mock implements CryptoRepository {}

void main() {
  late MockCryptoRepository mockRepository;

  setUp(() {
    mockRepository = MockCryptoRepository();
  });

  group('CryptoListNotifier (Riverpod 3.x) Tests', () {
    test('Debe emitir el estado inicial de carga y luego pasar a éxito con los datos', () async {
      final mockCryptos = [
        CryptoModel(id: 1, rank: 1, symbol: 'BTC', name: 'Bitcoin', priceUsd: 60000.0, changePercent24Hr: 1.5)
      ];

      when(() => mockRepository.getTopCryptos()).thenAnswer((_) async => mockCryptos);

      // CORRECCIÓN DEFINITIVA: Usamos 'var' para que Dart infiera internamente el tipo de la lista
      // sin obligarnos a importar o nombrar clases abstractas ocultas del paquete.
      var listOverrides = [
        cryptoRepositoryProvider.overrideWithValue(mockRepository),
      ];

      final container = ProviderContainer(overrides: listOverrides);
      addTearDown(container.dispose);

      // Verificamos el estado de carga inicial
      expect(
        container.read(cryptoListProvider),
        const AsyncValue<List<CryptoModel>>.loading(),
      );

      // Esperamos la resolución del Notifier
      final result = await container.read(cryptoListProvider.future);

      // Validamos los datos obtenidos
      expect(result, mockCryptos);
      
      // Validamos la mutación exitosa a AsyncData
      expect(
        container.read(cryptoListProvider),
        AsyncValue.data(mockCryptos),
      );
    });
  });
}