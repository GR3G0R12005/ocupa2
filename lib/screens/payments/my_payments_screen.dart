import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../models/payment.dart';
import '../../services/api_service.dart';
import '../../widgets/async_view.dart';

class MyPaymentsScreen extends StatelessWidget {
  const MyPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final api = context.read<ApiService>();
    return AsyncView<List<Payment>>(
      loader: () => api.myPayments(),
      emptyMessage: 'No has realizado pagos todavía.',
      builder: (context, payments, reload) => RefreshIndicator(
        onRefresh: reload,
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: payments.length,
          itemBuilder: (context, i) {
            final p = payments[i];
            final approved = (p.status ?? '').toLowerCase().contains('approv') ||
                (p.status ?? '').toLowerCase().contains('aprob') ||
                p.status == null;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      (approved ? Colors.green : Colors.red).withValues(alpha: 0.15),
                  child: Icon(approved ? Icons.check : Icons.close,
                      color: approved ? Colors.green : Colors.red),
                ),
                title: Text(
                  Fmt.money(p.amount, currency: p.currency ?? 'USD'),
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (p.createdAt != null) Text(Fmt.dateTime(p.createdAt)),
                    if (p.cardLast4 != null) Text('•••• ${p.cardLast4}'),
                  ],
                ),
                trailing: Text(p.status ?? 'Aprobado',
                    style: TextStyle(
                        color: approved ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w600)),
              ),
            );
          },
        ),
      ),
    );
  }
}
