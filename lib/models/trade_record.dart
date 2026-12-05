class TradeRecord {
  final int id;
  final int accountId;
  final String positionId;
  final String symbol;
  final String direction;
  final double entryVolume;
  final double exitVolume;
  final double entryPrice;
  final double exitPrice;
  final double netResult;
  final int durationSeconds;
  final String status;
  final String reason;
  final String updatedAt;

  const TradeRecord({
    required this.id,
    required this.accountId,
    required this.positionId,
    required this.symbol,
    required this.direction,
    required this.entryVolume,
    required this.exitVolume,
    required this.entryPrice,
    required this.exitPrice,
    required this.netResult,
    required this.durationSeconds,
    required this.status,
    required this.reason,
    required this.updatedAt,
  });

  bool get isWin => netResult > 0;
  bool get isLoss => netResult < 0;
  bool get isBuy => direction.toUpperCase() == 'BUY';

  String get formattedDuration {
    if (durationSeconds < 60) return '${durationSeconds}s';
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    if (minutes < 60) return '${minutes}m ${seconds}s';
    final hours = minutes ~/ 60;
    final remMinutes = minutes % 60;
    return '${hours}h ${remMinutes}m';
  }

  factory TradeRecord.fromJson(Map<String, dynamic> json) {
    return TradeRecord(
      id: (json['id'] as num?)?.toInt() ?? 0,
      accountId: (json['account_id'] as num?)?.toInt() ?? 1,
      positionId: json['position_id']?.toString() ?? '',
      symbol: json['symbol']?.toString() ?? 'UNKNOWN',
      direction: json['direction']?.toString() ?? 'BUY',
      entryVolume: (json['entry_volume'] as num?)?.toDouble() ?? 0.0,
      exitVolume: (json['exit_volume'] as num?)?.toDouble() ?? 0.0,
      entryPrice: (json['entry_price'] as num?)?.toDouble() ?? 0.0,
      exitPrice: (json['exit_price'] as num?)?.toDouble() ?? 0.0,
      netResult: (json['net_result'] as num?)?.toDouble() ?? 0.0,
      durationSeconds: (json['duration_seconds'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? 'CLOSED',
      reason: json['reason']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'account_id': accountId,
      'position_id': positionId,
      'symbol': symbol,
      'direction': direction,
      'entry_volume': entryVolume,
      'exit_volume': exitVolume,
      'entry_price': entryPrice,
      'exit_price': exitPrice,
      'net_result': netResult,
      'duration_seconds': durationSeconds,
      'status': status,
      'reason': reason,
      'updated_at': updatedAt,
    };
  }
}