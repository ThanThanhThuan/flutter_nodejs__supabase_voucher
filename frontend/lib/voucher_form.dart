import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/voucher_provider.dart';
import 'providers/contact_provider.dart';
import 'models/contact.dart';

class VoucherForm extends ConsumerStatefulWidget {
  const VoucherForm({super.key});

  @override
  ConsumerState<VoucherForm> createState() => _VoucherFormState();
}

class _VoucherFormState extends ConsumerState<VoucherForm> {
  final _codeCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  DateTime _issueDate = DateTime.now();

  // Temporary storage for the details being built
  // Maps a Contact Object to a Credit Amount
  final List<Map<String, dynamic>> _tempDetails = [];

  Contact? _selectedContact;
  final _creditAmountCtrl = TextEditingController();

  void _addDetail() {
    if (_selectedContact == null || _creditAmountCtrl.text.isEmpty) return;

    setState(() {
      _tempDetails.add({
        'contact': _selectedContact, // For UI display
        'contactId': _selectedContact!.id, // For Backend
        'creditToAdd': double.parse(_creditAmountCtrl.text), // For Backend
      });
      _selectedContact = null;
      _creditAmountCtrl.clear();
    });
  }

  void _submit() {
    if (_codeCtrl.text.isEmpty) return;

    // Prepare data for provider
    final detailsToSend = _tempDetails
        .map(
          (e) => {'contactId': e['contactId'], 'creditToAdd': e['creditToAdd']},
        )
        .toList();

    ref
        .read(voucherProvider.notifier)
        .addVoucher(_codeCtrl.text, _descCtrl.text, _issueDate, detailsToSend);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final contacts = ref.watch(
      contactProvider,
    ); // Fetch contacts to populate dropdown

    return Padding(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text("Create Voucher", style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),

          // Basic Info
          TextField(
            controller: _codeCtrl,
            decoration: const InputDecoration(labelText: "Voucher Code"),
          ),
          TextField(
            controller: _descCtrl,
            decoration: const InputDecoration(labelText: "Description"),
          ),

          // Date Picker
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text("Date: ${_issueDate.toIso8601String().split('T')[0]}"),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _issueDate,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (d != null) setState(() => _issueDate = d);
            },
          ),
          const Divider(),

          // --- Add Details Section ---
          const Text(
            "Add Contacts to Voucher",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<Contact>(
                  isExpanded: true,
                  hint: const Text("Select Contact"),
                  value: _selectedContact,
                  items: contacts
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(c.name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _selectedContact = val),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _creditAmountCtrl,
                  decoration: const InputDecoration(labelText: "Credit"),
                  keyboardType: TextInputType.number,
                ),
              ),
              IconButton(
                onPressed: _addDetail,
                icon: const Icon(Icons.add_circle, color: Colors.teal),
              ),
            ],
          ),

          // List of added details (Preview)
          Container(
            height: 100,
            margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: _tempDetails.isEmpty
                ? const Center(child: Text("No contacts added yet"))
                : ListView.builder(
                    itemCount: _tempDetails.length,
                    itemBuilder: (ctx, i) {
                      final item = _tempDetails[i];
                      return ListTile(
                        dense: true,
                        title: Text((item['contact'] as Contact).name),
                        trailing: Text("+ ${item['creditToAdd']}"),
                        leading: IconButton(
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            color: Colors.red,
                            size: 20,
                          ),
                          onPressed: () =>
                              setState(() => _tempDetails.removeAt(i)),
                        ),
                      );
                    },
                  ),
          ),

          ElevatedButton(
            onPressed: _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
            ),
            child: const Text("Save Voucher"),
          ),
        ],
      ),
    );
  }
}
