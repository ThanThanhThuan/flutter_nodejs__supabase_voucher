import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/voucher_page.dart';
import 'package:image_picker/image_picker.dart';
import 'package:transparent_image/transparent_image.dart';
import 'providers/contact_provider.dart';
import 'models/contact.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Slivers & Riverpod',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: const MainScreen(), // Use MainScreen instead of HomePage(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;
  final _pages = [const HomePage(), const VoucherPage()]; // Import VoucherPage

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.contacts),
            label: "Contacts",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_offer),
            label: "Vouchers",
          ),
        ],
      ),
    );
  }
}

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  void _showContactModal(BuildContext context, {Contact? contact}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => ContactForm(existingContact: contact),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contacts = ref.watch(contactProvider);

    return Scaffold(
      // --- SLIVER STRUCTURE STARTS HERE ---
      body: CustomScrollView(
        slivers: [
          // 1. Sliver App Bar (Floats and snaps)
          const SliverAppBar(
            floating: true,
            pinned: true,
            expandedHeight: 150.0,
            flexibleSpace: FlexibleSpaceBar(
              title: Text("THAN - Contacts"),
              centerTitle: true,
              background: Image(
                image: NetworkImage(
                  'https://images.unsplash.com/photo-1519389950473-47ba0277781c?ixlib=rb-1.2.1&auto=format&fit=crop&w=1350&q=80',
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // 2. Sliver List (The content)
          contacts.isEmpty
              ? const SliverFillRemaining(
                  child: Center(child: Text("No contacts yet")),
                )
              : SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final contact = contacts[index];
                    return Dismissible(
                      key: ValueKey(contact.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) {
                        ref
                            .read(contactProvider.notifier)
                            .deleteContact(contact.id);
                      },
                      child: Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        child: ListTile(
                          // NEW: Add Tap Handler
                          onTap: () =>
                              _showContactModal(context, contact: contact),
                          leading: CircleAvatar(
                            backgroundColor: Colors.grey[200],
                            backgroundImage: contact.imageUrl != null
                                ? NetworkImage(contact.imageUrl!)
                                : null,
                            child: contact.imageUrl == null
                                ? const Icon(Icons.person)
                                : null,
                          ),
                          title: Text(contact.name),
                          subtitle: Text(contact.phone),
                          trailing: Text(
                            "\$${contact.credit.toStringAsFixed(2)}",
                          ),
                        ),
                      ),
                    );
                  }, childCount: contacts.length),
                ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        // Call without arguments for ADD mode
        onPressed: () => _showContactModal(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  // Helper to show the add form
  // void _showAddContactModal(BuildContext context, WidgetRef ref) {
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     builder: (_) => Padding(
  //       padding: EdgeInsets.only(
  //         bottom: MediaQuery.of(context).viewInsets.bottom,
  //       ),
  //       child: const ContactForm(),
  //     ),
  //   );
  // }
}

class ContactForm extends ConsumerStatefulWidget {
  final Contact?
  existingContact; // If null, we are adding. If not, we are editing.

  const ContactForm({super.key, this.existingContact});

  @override
  ConsumerState<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends ConsumerState<ContactForm> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _creditController;

  File? _newImageFile; // For new uploads
  DateTime? _selectedDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final c = widget.existingContact;
    _nameController = TextEditingController(text: c?.name ?? '');
    _phoneController = TextEditingController(text: c?.phone ?? '');
    _creditController = TextEditingController(
      text: c?.credit.toString() ?? '0',
    );
    _selectedDate = c?.dateOfBirth;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _creditController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _newImageFile = File(picked.path));
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit() async {
    if (_nameController.text.isEmpty) return;

    setState(() => _isLoading = true);
    final notifier = ref.read(contactProvider.notifier);
    final creditVal = double.tryParse(_creditController.text) ?? 0.0;

    if (widget.existingContact == null) {
      // --- ADD MODE ---
      await notifier.addContact(
        _nameController.text,
        _phoneController.text,
        _newImageFile,
        _selectedDate,
        creditVal,
      );
    } else {
      // --- EDIT MODE ---
      await notifier.editContact(
        id: widget.existingContact!.id,
        name: _nameController.text,
        phone: _phoneController.text,
        credit: creditVal,
        dob: _selectedDate,
        image: _newImageFile, // Only send if user picked a new one
      );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingContact != null;

    // Logic to decide what image to show
    ImageProvider? bgImage;
    if (_newImageFile != null) {
      bgImage = FileImage(_newImageFile!); // New local image
    } else if (isEditing && widget.existingContact!.imageUrl != null) {
      bgImage = NetworkImage(
        widget.existingContact!.imageUrl!,
      ); // Existing network image
    }

    return Padding(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isEditing ? "Edit Contact" : "Add New Contact",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: bgImage,
                  child: bgImage == null ? const Icon(Icons.add_a_photo) : null,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  _newImageFile != null
                      ? "New Image Selected"
                      : (isEditing ? "Tap to change image" : "Pick an Image"),
                ),
              ),
            ],
          ),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          TextField(
            controller: _phoneController,
            decoration: const InputDecoration(labelText: 'Phone'),
            keyboardType: TextInputType.phone,
          ),
          TextField(
            controller: _creditController,
            decoration: const InputDecoration(labelText: 'Credit'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),

          Row(
            children: [
              Text(
                _selectedDate == null
                    ? "No DOB"
                    : "DOB: ${_selectedDate!.toIso8601String().split('T')[0]}",
              ),
              const Spacer(),
              TextButton(
                onPressed: _pickDate,
                child: const Text("Select Date"),
              ),
            ],
          ),

          const SizedBox(height: 20),
          _isLoading
              ? const CircularProgressIndicator()
              : ElevatedButton(
                  onPressed: _submit,
                  child: Text(isEditing ? "Update Contact" : "Save Contact"),
                ),
        ],
      ),
    );
  }
}
