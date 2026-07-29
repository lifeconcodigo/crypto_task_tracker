import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:crypto_task_tracker/presentation/screens/home_screen.dart';
import 'package:crypto_task_tracker/features/crypto/presentation/crypto_provider.dart';
import 'package:crypto_task_tracker/features/crypto/data/crypto_model.dart';

// 1. Creamos un Notifier simulado para el test que hereda de tu Notifier real.
// Al sobreescribir 'build', evitamos que intente usar el repositorio o hacer peticiones HTTP.
class MockCryptoListNotifier extends CryptoListNotifier {
  @override
  Future<List<CryptoModel>> build() async {
    return []; // Devolvemos una lista vacía inmediata y síncrona
  }
}

void main() {
  testWidgets('Smoke test de la pantalla principal', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // 2. CORREGIDO: Usamos overrideWith pasando una función flecha limpia () => Instancia
          cryptoListProvider.overrideWith(() => MockCryptoListNotifier()),
        ],
        child: const MaterialApp(
          home: HomeScreen(),
        ),
      ),
    );

    // Dejamos que el árbol de widgets se asiente por completo
    await tester.pumpAndSettle();

    // Verificamos que los elementos estáticos de la interfaz se rendericen con éxito
    expect(find.text('Crypto & Task Tracker'), findsOneWidget);
    expect(find.text('Mercado'), findsOneWidget);
    expect(find.text('Mis Tareas'), findsOneWidget);
  });
}