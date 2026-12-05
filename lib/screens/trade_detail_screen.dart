import 'package:flutter/material.dart';
import '../models/trade_record.dart';

class TradeDetailScreen extends StatelessWidget {
  final TradeRecord trade;

  const TradeDetailScreen({super.key, required this.trade});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWin = trade.netResult > 0;
    final isLoss = trade.netResult < 0;
    final resultColor = isWin
        ? Colors.green
        : isLoss
            ? Colors.redAccent
            : theme.colorScheme.onSurface;

    final sign = trade.netResult > 0 ? '+' : '';

    return Scaffold(
      appBar: AppBar(
        title: Text('${trade.symbol} (${trade.direction})'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'Net Result',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$sign${trade.netResult.toStringAsFixed(2)}',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: resultColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      Chip(
                        label: Text(trade.direction),
                        backgroundColor: trade.isBuy
                            ? Colors.teal.withValues(alpha: 0.15)
                            : Colors.orange.withValues(alpha: 0.15),
                      ),
                      Chip(label: Text(trade.status)),
                      Chip(label: Text('Account #${trade.accountId}')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Execution Breakdown',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Divider(height: 24),
                  _detailRow('Position ID', trade.positionId),
                  _detailRow('Entry Price', trade.entryPrice.toString()),
                  _detailRow('Exit Price', trade.exitPrice.toString()),
                  _detailRow('Entry Volume', '${trade.entryVolume} lots'),
                  _detailRow('Exit Volume', '${trade.exitVolume} lots'),
                  _detailRow('Duration', trade.formattedDuration),
                  _detailRow('Updated At', trade.updatedAt),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Setup & Review Notes',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    trade.reason.trim().isEmpty
                        ? 'No review notes recorded for this trade.'
                        : trade.reason,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}