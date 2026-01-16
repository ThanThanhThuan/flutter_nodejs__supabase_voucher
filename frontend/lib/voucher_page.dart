import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/voucher_provider.dart';
import 'voucher_form.dart';

class VoucherPage extends ConsumerWidget {
  const VoucherPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vouchers = ref.watch(voucherProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar(
            title: Text("Vouchers"),
            floating: true,
            pinned: true,
            backgroundColor: Colors.teal,
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final v = vouchers[index];
              return ExpansionTile(
                leading: const Icon(
                  Icons.confirmation_number,
                  color: Colors.teal,
                ),
                title: Text(
                  "${v.voucherCode} (${v.dateOfIssue.toIso8601String().split('T')[0]})",
                ),
                subtitle: Text(v.description),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () =>
                      ref.read(voucherProvider.notifier).deleteVoucher(v.id),
                ),
                children: v.details.map((detail) {
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.person_outline),
                    title: Text(detail.contact?.name ?? "Unknown Contact"),
                    trailing: Text(
                      "+ \$${detail.creditToAdd}",
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }).toList(),
              );
            }, childCount: vouchers.length),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => const VoucherForm(),
          );
        },
      ),
    );
  }
}
