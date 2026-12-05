import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/trade_record.dart';

class TradesPageResult {
  final List<TradeRecord> trades;
  final int totalCount;

  const TradesPageResult({required this.trades, required this.totalCount});
}

class TradeApiService {
  final http.Client client;

  TradeApiService({http.Client? client}) : client = client ?? http.Client();

  Future<TradesPageResult> fetchTrades({
    required String baseUrl,
    int accountId = 1,
    int limit = 50,
    int offset = 0,
  }) async {
    final cleanBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;

    final uri = Uri.parse('$cleanBase/trades').replace(
      queryParameters: {
        'account_id': accountId.toString(),
        'limit': limit.toString(),
        'offset': offset.toString(),
      },
    );

    final response = await client
        .get(uri, headers: {'accept': 'application/json'})
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      throw Exception('FastAPI returned HTTP ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final rawTrades = (decoded['trades'] as List<dynamic>? ?? []);
    final trades = rawTrades
        .map((item) => TradeRecord.fromJson(item as Map<String, dynamic>))
        .toList();

    final count = (decoded['count'] as num?)?.toInt() ?? trades.length;
    return TradesPageResult(trades: trades, totalCount: count);
  }

  List<TradeRecord> getDemoTrades() {
    return const [
      TradeRecord(
        id: 1,
        accountId: 1,
        positionId: '10931497907',
        symbol: 'USDHKD',
        direction: 'BUY',
        entryVolume: 0.01,
        exitVolume: 0.01,
        entryPrice: 7.84824,
        exitPrice: 7.84812,
        netResult: -0.02,
        durationSeconds: 166,
        status: 'CLOSED',
        reason: 'Tight range scalp test',
        updatedAt: '2026-11-14 23:11:48',
      ),
      TradeRecord(
        id: 2,
        accountId: 1,
        positionId: '10931504812',
        symbol: 'XAUUSD',
        direction: 'BUY',
        entryVolume: 0.05,
        exitVolume: 0.05,
        entryPrice: 2638.40,
        exitPrice: 2654.20,
        netResult: 79.00,
        durationSeconds: 14820,
        status: 'CLOSED',
        reason: 'H4 demand bounce + CPI pullback',
        updatedAt: '2026-11-18 16:40:12',
      ),
      TradeRecord(
        id: 3,
        accountId: 1,
        positionId: '10931519234',
        symbol: 'BTCUSD',
        direction: 'BUY',
        entryVolume: 0.02,
        exitVolume: 0.02,
        entryPrice: 91450.00,
        exitPrice: 93800.00,
        netResult: 47.00,
        durationSeconds: 28900,
        status: 'CLOSED',
        reason: 'H4 breakout retest',
        updatedAt: '2026-11-21 19:05:33',
      ),
      TradeRecord(
        id: 4,
        accountId: 1,
        positionId: '10931528401',
        symbol: 'USDCHF',
        direction: 'SELL',
        entryVolume: 0.10,
        exitVolume: 0.10,
        entryPrice: 0.88650,
        exitPrice: 0.88810,
        netResult: -18.02,
        durationSeconds: 7450,
        status: 'CLOSED',
        reason: 'Stopped out at H4 resistance',
        updatedAt: '2026-11-24 11:22:09',
      ),
      TradeRecord(
        id: 5,
        accountId: 1,
        positionId: '10931539910',
        symbol: 'USOIL',
        direction: 'SELL',
        entryVolume: 0.05,
        exitVolume: 0.05,
        entryPrice: 70.45,
        exitPrice: 68.90,
        netResult: 77.50,
        durationSeconds: 19200,
        status: 'CLOSED',
        reason: 'Daily supply rejection',
        updatedAt: '2026-11-28 15:50:44',
      ),
    ];
  }
}