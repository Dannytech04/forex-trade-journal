import 'package:flutter/material.dart';
import '../providers/trade_provider.dart';
import 'trade_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  final TradeProvider provider;

  const DashboardScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final net = provider.netProfitLoss;
    final netColor = net > 0
        ? Colors.green
        : net < 0
            ? Colors.redAccent
            : theme.colorScheme.onSurface;
    final netSign = net > 0 ? '+' : '';

    return RefreshIndicator(
      onRefresh: provider.syncTrades,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (provider.statusMessage != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: provider.isError
                    ? Colors.redAccent.withValues(alpha: 0.14)
                    : theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    provider.isError
                        ? Icons.cloud_off
                        : provider.useDemoMode
                            ? Icons.science_outlined
                            : Icons.cloud_done_outlined,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      provider.statusMessage!,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 18),
                    tooltip: 'Sync Now',
                    onPressed: provider.isLoading ? null : provider.syncTrades,
                  ),
                ],
              ),
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Net Profit / Loss (Account #${provider.accountId})',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$netSign${net.toStringAsFixed(2)}',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: netColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Gross Profit: +${provider.grossProfit.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Gross Loss: -${provider.grossLoss.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _statCard(
                  context,
                  label: 'Win Rate',
                  value: '${provider.winRate.toStringAsFixed(1)}%',
                  sub: '${provider.winningTrades}W / ${provider.losingTrades}L',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _statCard(
                  context,
                  label: 'Profit Factor',
                  value: provider.profitFactor.toStringAsFixed(2),
                  sub: '${provider.totalTrades} total trades',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Recent Trades',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          if (provider.allTrades.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text('No trades available. Pull down to sync.'),
                ),
              ),
            )
          else
            ...provider.allTrades.take(5).map((trade) {
              final sign = trade.netResult > 0 ? '+' : '';
              final color = trade.netResult > 0
                  ? Colors.green
                  : trade.netResult < 0
                      ? Colors.redAccent
                      : theme.colorScheme.onSurface;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: trade.isBuy
                        ? Colors.teal.withValues(alpha: 0.15)
                        : Colors.orange.withValues(alpha: 0.15),
                    child: Text(
                      trade.direction,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    trade.symbol,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${trade.entryVolume} lots • ${trade.updatedAt}',
                  ),
                  trailing: Text(
                    '$sign${trade.netResult.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                      fontSize: 15,
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TradeDetailScreen(trade: trade),
                      ),
                    );
                  },
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _statCard(
    BuildContext context, {
    required String label,
    required String value,
    required String sub,
  }) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(sub, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}