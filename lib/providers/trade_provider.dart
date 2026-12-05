import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/trade_record.dart';
import '../services/trade_api_service.dart';
import '../services/trade_cache_db.dart';

class TradeProvider extends ChangeNotifier {
  final TradeApiService _apiService;

  TradeProvider({TradeApiService? apiService})
      : _apiService = apiService ?? TradeApiService();

  List<TradeRecord> _trades = [];
  bool _isLoading = false;
  bool _isDarkMode = true;
  bool _useDemoMode = true;
  String _baseUrl = 'http://192.168.1.100:8000';
  int _accountId = 1;
  String _selectedOutcomeFilter = 'ALL'; // ALL, WIN, LOSS
  String _searchQuery = '';
  String? _statusMessage;
  bool _isError = false;

  List<TradeRecord> get allTrades => _trades;
  bool get isLoading => _isLoading;
  bool get isDarkMode => _isDarkMode;
  bool get useDemoMode => _useDemoMode;
  String get baseUrl => _baseUrl;
  int get accountId => _accountId;
  String get selectedOutcomeFilter => _selectedOutcomeFilter;
  String get searchQuery => _searchQuery;
  String? get statusMessage => _statusMessage;
  bool get isError => _isError;

  List<TradeRecord> get filteredTrades {
    return _trades.where((trade) {
      final matchesOutcome = switch (_selectedOutcomeFilter) {
        'WIN' => trade.netResult > 0,
        'LOSS' => trade.netResult < 0,
        _ => true,
      };
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          trade.symbol.toLowerCase().contains(q) ||
          trade.positionId.toLowerCase().contains(q) ||
          trade.reason.toLowerCase().contains(q);
      return matchesOutcome && matchesQuery;
    }).toList();
  }

  int get totalTrades => _trades.length;
  int get winningTrades => _trades.where((t) => t.netResult > 0).length;
  int get losingTrades => _trades.where((t) => t.netResult < 0).length;

  double get winRate {
    if (_trades.isEmpty) return 0.0;
    return (winningTrades / _trades.length) * 100.0;
  }

  double get netProfitLoss {
    return _trades.fold(0.0, (sum, t) => sum + t.netResult);
  }

  double get grossProfit {
    return _trades
        .where((t) => t.netResult > 0)
        .fold(0.0, (sum, t) => sum + t.netResult);
  }

  double get grossLoss {
    return _trades
        .where((t) => t.netResult < 0)
        .fold(0.0, (sum, t) => sum + t.netResult.abs());
  }

  double get profitFactor {
    if (grossLoss == 0) return grossProfit > 0 ? 99.9 : 0.0;
    return grossProfit / grossLoss;
  }

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('isDarkMode') ?? true;
    _useDemoMode = prefs.getBool('useDemoMode') ?? true;
    _baseUrl = prefs.getString('baseUrl') ?? 'http://192.168.1.100:8000';
    _accountId = prefs.getInt('accountId') ?? 1;
    await syncTrades();
  }

  Future<void> syncTrades() async {
    _isLoading = true;
    _isError = false;
    notifyListeners();

    if (_useDemoMode) {
      _trades = _apiService.getDemoTrades();
      _statusMessage = 'Demo Mode active (${_trades.length} sample trades)';
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final result = await _apiService.fetchTrades(
        baseUrl: _baseUrl,
        accountId: _accountId,
      );
      _trades = result.trades;
      await TradeCacheDb.saveTrades(_trades);
      _statusMessage = 'Synced ${_trades.length} trades from FastAPI';
      _isError = false;
    } catch (e) {
      final cached = await TradeCacheDb.getCachedTrades(accountId: _accountId);
      _trades = cached;
      _isError = true;
      _statusMessage = cached.isNotEmpty
          ? 'Server unreachable — showing ${cached.length} cached trades'
          : 'Could not reach FastAPI at $_baseUrl';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setOutcomeFilter(String filter) {
    _selectedOutcomeFilter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> updateConnectionSettings({
    required String newBaseUrl,
    required int newAccountId,
    required bool demoMode,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = newBaseUrl.trim();
    _accountId = newAccountId;
    _useDemoMode = demoMode;
    await prefs.setString('baseUrl', _baseUrl);
    await prefs.setInt('accountId', _accountId);
    await prefs.setBool('useDemoMode', _useDemoMode);
    await syncTrades();
  }

  Future<void> toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = value;
    await prefs.setBool('isDarkMode', value);
    notifyListeners();
  }
}