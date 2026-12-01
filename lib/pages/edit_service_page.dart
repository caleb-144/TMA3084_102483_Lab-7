
import 'package:material_ui/material_ui.dart';
import '../services/firestore_service.dart';

class EditServicePage extends StatefulWidget {
  final String id;
  final Map<String, dynamic> data;

  const EditServicePage({
    super.key,
    required this.id,
    required this.data,
  });

  @override
  State<EditServicePage> createState() =>
      _EditServicePageState();
}

class _EditServicePageState extends State<EditServicePage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _name;
  late TextEditingController _location;
  late TextEditingController _description;

  late String _category;
  late String _status;

  bool _loading = false;

  final List<String> _categories = [
    'Electrical',
    'Plumbing',
    'Internet / Wi-Fi',
    'Cleaning',
    'Furniture',
    'Others',
  ];

  final List<String> _statuses = [
    'Pending',
    'In Progress',
    'Completed',
  ];

  @override
  void initState() {
    super.initState();

    _name = TextEditingController(
      text: widget.data['name'] ?? '',
    );

    _location = TextEditingController(
      text: widget.data['location'] ?? '',
    );

    _description = TextEditingController(
      text: widget.data['description'] ?? '',
    );

    _category = widget.data['category'] ?? 'Electrical';
    _status = widget.data['status'] ?? 'Pending';

    if (!_categories.contains(_category)) {
      _category = 'Others';
    }

    if (!_statuses.contains(_status)) {
      _status = 'Pending';
    }
  }

  Future<void> _update() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await FirestoreService().updateService(
        id: widget.id,
        name: _name.text.trim(),
        category: _category,
        location: _location.text.trim(),
        description: _description.text.trim(),
        status: _status,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Service updated successfully!'),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Service'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const Icon(
                    Icons.edit_note,
                    size: 70,
                    color: Color(0xFF128B80),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Update Service Request',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 25),
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: 'Service Name',
                      prefixIcon: Icon(Icons.build),
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Enter service name'
                            : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category),
                    ),
                    items: _categories.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _category = value!);
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _location,
                    decoration: const InputDecoration(
                      labelText: 'Location',
                      prefixIcon: Icon(Icons.location_on),
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Enter location'
                            : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _description,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      alignLabelWithHint: true,
                      prefixIcon: Icon(Icons.description),
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Enter description'
                            : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      prefixIcon: Icon(Icons.info_outline),
                    ),
                    items: _statuses.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _status = value!);
                    },
                  ),
                  const SizedBox(height: 25),
                  FilledButton.icon(
                    onPressed: _loading ? null : _update,
                    icon: const Icon(Icons.save),
                    label: Text(
                      _loading
                          ? 'Updating...'
                          : 'Update Service',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
