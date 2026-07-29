import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/crypto/presentation/crypto_provider.dart';

class CryptoListView extends ConsumerWidget {
  const CryptoListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Escuchamos el estado asíncrono del proveedor de la API
    final cryptoAsync = ref.watch(cryptoListProvider);

    return cryptoAsync.when(
      // 1. Estado de Éxito: Se ejecuta cuando los datos de CoinMarketCap ya están listos
      data: (cryptos) {
        return RefreshIndicator(
          onRefresh: () => ref.read(cryptoListProvider.notifier).refreshCryptoList(),
          child: ListView.builder(
            itemCount: cryptos.length,
            itemBuilder: (context, index) {
              final crypto = cryptos[index];
              final isNegative = crypto.changePercent24Hr < 0;

              return ListTile(
                leading: CircleAvatar(
                  child: Text(crypto.symbol),
                ),
                title: Text(crypto.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('#${crypto.rank}'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$${crypto.priceUsd.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Text(
                      '${isNegative ? "" : "+"}${crypto.changePercent24Hr.toStringAsFixed(2)}%',
                      style: TextStyle(
                        color: isNegative ? Colors.red : Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
      // 2. Estado de Error: Si falla la API, la red o el token de CMC
      error: (error, stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(
                'Error: ${error.toString().replaceAll('Exception: ', '')}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => ref.read(cryptoListProvider.notifier).refreshCryptoList(),
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
      // 3. Estado de Carga: Mientras Dio hace la petición HTTP
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}