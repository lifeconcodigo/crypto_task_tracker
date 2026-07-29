import 'package:flutter_test/flutter_test.dart';
import 'package:crypto_task_tracker/features/crypto/data/crypto_model.dart';

void main() {
  group('CryptoModel Test', () {
    test('Debe parsear correctamente el JSON anidado de CoinMarketCap', () {
      // Forzamos explícitamente que sea Map<String, dynamic> para simular un JSON real decodificado
      final Map<String, dynamic> mockJson = {
        "id": 1,
        "name": "Bitcoin",
        "symbol": "BTC",
        "cmc_rank": 1,
        "quote": [
          <String, dynamic>{
            "symbol": "USD",
            "price": 63939.65,
            "percent_change_24h": 0.023
          }
        ]
      };

      // Ejecutamos el mapeo
      final crypto = CryptoModel.fromJson(mockJson);

      // Verificaciones principales
      expect(crypto.id, 1);
      expect(crypto.name, 'Bitcoin');
      expect(crypto.symbol, 'BTC');
      expect(crypto.rank, 1);
      expect(crypto.priceUsd, 63939.65);
      expect(crypto.changePercent24Hr, 0.023);
    });
  });
}