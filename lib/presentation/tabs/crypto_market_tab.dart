import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/crypto/presentation/crypto_provider.dart';
import '../../theme/app_theme.dart';

class CryptoMarketTab extends ConsumerWidget {
  const CryptoMarketTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cryptoAsync = ref.watch(cryptoListProvider);

return cryptoAsync.when(
      loading: () => const _LoadingView(),
      error: (err, stack) {
        // 🚨 IMPRIMIR EL ERROR Y EL STACK TRACE EN LA TERMINAL
        debugPrint('════════════════ LOG DE ERROR EN CRYPTO TAB ════════════════');
        debugPrint('Mensaje de Error: $err');
        debugPrint('Stack Trace:\n$stack');
        debugPrint('════════════════════════════════════════════════════════════');

        return _ErrorView(
          message: err.toString(),
          onRetry: () =>
              ref.read(cryptoListProvider.notifier).refreshCryptoList(),
        );
      },
      data: (cryptos) {
        if (cryptos.isEmpty) {
          return const _EmptyView();
        }
        return _CryptoListView(
          cryptos: cryptos,
          onRefresh: () =>
              ref.read(cryptoListProvider.notifier).refreshCryptoList(),
        );
      },
    );
  }
}

// ─────────────────────────────────────────
// Lista principal
// ─────────────────────────────────────────
class _CryptoListView extends StatelessWidget {
  final List<dynamic> cryptos;
  final Future<void> Function() onRefresh;

  const _CryptoListView({required this.cryptos, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppTheme.navy,
      strokeWidth: 2,
      onRefresh: onRefresh,
      child: CustomScrollView(
        slivers: [
          // Encabezado tipo "page header" del dashboard
          SliverToBoxAdapter(child: _MarketHeader(total: cryptos.length)),
          // Lista de items
          SliverPadding(
            padding: const EdgeInsets.only(
                left: 16, right: 16, top: 4, bottom: 24),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) =>
                    _CryptoCard(crypto: cryptos[index]),
                childCount: cryptos.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// Encabezado de sección (estilo navy del dashboard)
// ─────────────────────────────────────────
class _MarketHeader extends StatelessWidget {
  final int total;
  const _MarketHeader({required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      decoration: const BoxDecoration(
        color: AppTheme.navy,
        // Borde dorado inferior (accent bar del dashboard)
        border: Border(
          bottom: BorderSide(color: AppTheme.gold, width: 2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Mercado',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // Barra dorada decorativa (gold-bar del dashboard)
                  Container(
                    width: 32,
                    height: 2.5,
                    decoration: const BoxDecoration(
                      color: AppTheme.gold,
                      borderRadius: BorderRadius.all(Radius.circular(2)),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // Badge con total de monedas
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.gold.withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppTheme.gold.withValues(alpha: .4), width: 1),
                ),
                child: Text(
                  '$total activos',
                  style: const TextStyle(
                    color: AppTheme.gold,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Precios en tiempo real · USD',
            style: TextStyle(
              color: Colors.white.withValues(alpha: .5),
              fontSize: 12,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// Tarjeta de criptomoneda (estilo card del dashboard)
// ─────────────────────────────────────────
class _CryptoCard extends StatelessWidget {
  final dynamic crypto;
  const _CryptoCard({required this.crypto});

  @override
  Widget build(BuildContext context) {
    final isPositive = crypto.changePercent24Hr >= 0;
    final changeColor = isPositive ? AppTheme.success : AppTheme.danger;
    final changeBg = isPositive
        ? const Color(0xFF27640A).withValues(alpha: .08)
        : AppTheme.danger.withValues(alpha: .08);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(
          // Acento lateral izquierdo al estilo accent-top del dashboard
          left: BorderSide(
            color: isPositive ? AppTheme.success : AppTheme.danger,
            width: 3,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withValues(alpha: .06),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            // Rank badge (estilo CircleAvatar del dashboard topFacturadores)
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: crypto.rank == 1
                    ? AppTheme.gold
                    : AppTheme.navy.withValues(alpha: .08),
                border: Border.all(
                  color: crypto.rank == 1
                      ? AppTheme.gold
                      : AppTheme.navy.withValues(alpha: .15),
                  width: 1,
                ),
              ),
              child: Center(
                child: Text(
                  '#${crypto.rank}',
                  style: TextStyle(
                    color: crypto.rank == 1 ? AppTheme.navy : AppTheme.navy,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Nombre + símbolo
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    crypto.name,
                    style: const TextStyle(
                      color: AppTheme.navy,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.1,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    crypto.symbol.toUpperCase(),
                    style: const TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
            // Precio + variación
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${crypto.priceUsd.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppTheme.navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: changeBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${isPositive ? '+' : ''}${crypto.changePercent24Hr.toStringAsFixed(2)}%',
                    style: TextStyle(
                      color: changeColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// Estados: loading / error / empty
// ─────────────────────────────────────────
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        color: AppTheme.navy,
        strokeWidth: 2,
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppTheme.danger.withValues(alpha: .08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.wifi_off_rounded,
                  color: AppTheme.danger, size: 30),
            ),
            const SizedBox(height: 16),
            const Text(
              'Sin conexión al mercado',
              style: TextStyle(
                color: AppTheme.navy,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message.replaceAll('Exception: ', ''),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No hay criptomonedas disponibles.',
        style: TextStyle(color: AppTheme.textMuted, fontSize: 15),
      ),
    );
  }
}
