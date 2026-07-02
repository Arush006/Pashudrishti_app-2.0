import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';

class NewCaseScreen extends StatefulWidget {
  const NewCaseScreen({super.key});

  @override
  State<NewCaseScreen> createState() => _NewCaseScreenState();
}

class _NewCaseScreenState extends State<NewCaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedAnimalType = 'Cow';
  final List<String> _animalTypes = ['Cow', 'Buffalo', 'Goat', 'Sheep', 'Other'];

  final List<String> _availableSymptoms = [
    'High Fever',
    'Mild Fever',
    'Loss of Appetite',
    'Mouth Lesions',
    'Skin Lesions',
    'Foot Lesions',
    'Limping',
    'Coughing'
  ];
  final List<String> _selectedSymptoms = [];

  String? _selectedDoctorId;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Submit New Case', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Case Information',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Title field
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: 'Case Title',
                    hintText: 'e.g., High Fever and Lethargy',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.edit_note),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a case title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Animal Type Dropdown
                DropdownButtonFormField<String>(
                  value: _selectedAnimalType,
                  decoration: InputDecoration(
                    labelText: 'Animal Type',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.pets),
                  ),
                  items: _animalTypes.map((type) {
                    return DropdownMenuItem(value: type, child: Text(type));
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedAnimalType = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 20),

                // Symptoms section
                const Text(
                  'Select Symptoms',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 4.0,
                  children: _availableSymptoms.map((symptom) {
                    final isSelected = _selectedSymptoms.contains(symptom);
                    return FilterChip(
                      label: Text(symptom),
                      selected: isSelected,
                      selectedColor: theme.colorScheme.primary.withOpacity(0.2),
                      checkmarkColor: theme.colorScheme.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedSymptoms.add(symptom);
                          } else {
                            _selectedSymptoms.remove(symptom);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // Assign Doctor
                DropdownButtonFormField<String>(
                  value: _selectedDoctorId,
                  decoration: InputDecoration(
                    labelText: 'Assign Doctor (Optional)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.person_pin_rounded),
                  ),
                  hint: const Text('Choose a veterinary doctor'),
                  items: appState.doctors.map((doc) {
                    return DropdownMenuItem(
                      value: doc.id,
                      child: Text('${doc.name} (${doc.specialty})'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedDoctorId = value;
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Description field
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Case Details / Symptoms Description',
                    hintText: 'Describe the behavior, eating habits, and when symptoms started...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please describe the animal symptoms';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 28),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        final assignedDoc = _selectedDoctorId != null
                            ? appState.doctors.firstWhere((d) => d.id == _selectedDoctorId).name
                            : null;

                        final newCase = LivestockCase(
                          id: 'case${DateTime.now().millisecondsSinceEpoch}',
                          title: _titleController.text.trim(),
                          animalType: _selectedAnimalType,
                          date: DateTime.now(),
                          status: 'Pending',
                          symptoms: List.from(_selectedSymptoms),
                          description: _descriptionController.text.trim(),
                          doctorName: assignedDoc,
                        );

                        appState.addCase(newCase);

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Livestock Case registered successfully!')),
                        );

                        Navigator.pop(context);
                      }
                    },
                    child: const Text(
                      'Submit Case',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
