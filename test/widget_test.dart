import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:forex_trade_journal/main.dart';
import 'package:forex_trade_journal/models/trade_record.dart';
import 'package:forex_trade_journal/providers/trade_provider.dart';
import 'package:forex_trade_journal/services/trade_api_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'isDarkMode': true,
      'useDemoMode': true,
      'baseUrl': 'http://192.168.1.100:8000',
      'accountId': 1,
    });
  });

  test('TradeRecord.fromJson parses FastAPI trade payload accurately', () {
    final json = {
      'id': 1,
      'account_id': 1,
      'position_id': '10931497907',
      'symbol': 'USDHKD',
      'direction': 'BUY',
      'entry_volume': 0.01,
      'exit_volume': 0.01,
      'entry_price': 7.84824,
      'exit_price': 7.84812,
      'net_result': -0.02,
      'duration_seconds': 166,
      'status': 'CLOSED',
      'reason': '',
      'updated_at': '2026-11-14 23:11:48',
    };

    final trade = TradeRecord.fromJson(json);

    expect(trade.id, 1);
    expect(trade.symbol, 'USDHKD');
    expect(trade.direction, 'BUY');
    expect(trade.netResult, -0.02);
    expect(trade.isLoss, true);
    expect(trade.formattedDuration, '2m 46s');
  });

  test('TradeApiService fetches and parses FastAPI /trades response', () async {
    final mockClient = MockClient((request) async {
      expect(request.url.path, '/trades');
      expect(request.url.queryParameters['account_id'], '1');

      return http.Response(
        jsonEncode({
          'trades': [
            {
              'id': 10,
              'account_id': 1,
              'position_id': '99887766',
              'symbol': 'XAUUSD',
              'direction': 'SELL',
              'entry_volume': 0.05,
              'exit_volume': 0.05,
              'entry_price': 2650.0,
              'exit_price': 2635.0,
              'net_result': 75.0,
              'duration_seconds': 3600,
              'status': 'CLOSED',
              'reason': 'H4 rejection',
              'updated_at': '2026-12-05 08:30:00',
            }
          ],
          'count': 1,
          'limit': 50,
          'offset': 0,
        }),
        200,
      );
    });

    final apiService = TradeApiService(client: mockClient);
    final page = await apiService.fetchTrades(
      baseUrl: 'http://127.0.0.1:8000',
      accountId: 1,
    );

    expect(page.totalCount, 1);
    expect(page.trades.first.symbol, 'XAUUSD');
    expect(page.trades.first.netResult, 75.0);
  });

  test('TradeProvider computes win rate, net P&L, and outcome filters', () async {
    final provider = TradeProvider();
    await provider.initialize();

    expect(provider.totalTrades, 5);
    expect(provider.winningTrades, 3);
    expect(provider.losingTrades, 2);
    expect(provider.winRate, 60.0);
    expect(provider.netProfitLoss, closeTo(185.46, 0.01));

    provider.setOutcomeFilter('WIN');
    expect(provider.filteredTrades.length, 3);

    provider.setOutcomeFilter('LOSS');
    expect(provider.filteredTrades.length, 2);
  });

  testWidgets('Dashboard renders metrics and navigates to Trade Detail',
      (WidgetTester tester) async {
    final provider = TradeProvider();
    await provider.initialize();

    await tester.pumpWidget(ForexTradeJournalApp(provider: provider));
    await tester.pumpAndSettle();

    expect(find.text('DIZZZY Trade Dashboard'), findsOneWidget);
    expect(find.text('+185.46'), findsOneWidget);
    expect(find.text('60.0%'), findsOneWidget);

    await tester.tap(find.text('Trades'));
    await tester.pumpAndSettle();

    expect(find.text('Trade History'), findsOneWidget);

    await tester.tap(find.textContaining('XAUUSD'));
    await tester.pumpAndSettle();

    expect(find.text('Execution Breakdown'), findsOneWidget);
    expect(find.text('10931504812'), findsOneWidget);
  });
}