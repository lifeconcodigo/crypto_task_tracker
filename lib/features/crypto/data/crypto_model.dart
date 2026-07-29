class CryptoModel {
  final int id;
  final int rank;
  final String symbol;
  final String name;
  final double priceUsd;
  final double changePercent24Hr;

  CryptoModel({
    required this.id,
    required this.rank,
    required this.symbol,
    required this.name,
    required this.priceUsd,
    required this.changePercent24Hr,
  });

  factory CryptoModel.fromJson(Map<String, dynamic> json) {
    // 1. Navegamos al mapa interno quote -> USD
    final usdQuote = json['quote']?['USD'] as Map<String, dynamic>? ?? {};

    return CryptoModel(
      id: json['id'] as int? ?? 0,
      // CoinMarketCap usa 'cmc_rank', no 'rank'
      rank: json['cmc_rank'] as int? ?? (json['rank'] as int? ?? 0), 
      symbol: json['symbol'] as String? ?? '',
      name: json['name'] as String? ?? '',
      // Extraemos el precio y el cambio desde usdQuote
      priceUsd: (usdQuote['price'] as num?)?.toDouble() ?? 0.0,
      changePercent24Hr: (usdQuote['percent_change_24h'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
