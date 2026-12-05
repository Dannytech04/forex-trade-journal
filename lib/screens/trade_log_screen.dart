import 'package:flutter/material.dart';
import '../providers/trade_provider.dart';
import 'trade_detail_screen.dart';

class TradeLogScreen extends StatelessWidget {
  final TradeProvider provider;

  const TradeLogScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final trades = provider.filteredTrades;
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search symbol, position ID, or notes...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: provider.setSearchQuery,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: ['ALL', 'WIN', 'LOSS'].map((filter) {
              final selected = provider.selectedOutcomeFilter == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(filter),
                  selected: selected,
                  onSelected: (_) => provider.setOutcomeFilter(filter),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: RefreshIndicator(
            onRefresh: provider.syncTrades,
            child: trades.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 80),
                      Center(child: Text('No matching trades found.')),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: trades.length,
                    itemBuilder: (context, index) {
                      final trade = trades[index];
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
                            '${trade.symbol}  •  #${trade.positionId}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${trade.entryPrice} → ${trade.exitPrice} (${trade.formattedDuration})',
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
                    },
                  ),
          ),
        ),
      ],
    );
  }
}