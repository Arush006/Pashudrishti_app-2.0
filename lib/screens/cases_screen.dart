import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import 'new_case_screen.dart';

class CasesScreen extends StatefulWidget {
  const CasesScreen({super.key});

  @override
  State<CasesScreen> createState() => _CasesScreenState();
}

class _CasesScreenState extends State<CasesScreen> {
  String _statusFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final theme = Theme.of(context);

    // Filter cases based on selected chip
    final filteredCases = appState.cases.where((c) {
      if (_statusFilter == 'All') return true;
      return c.status == _statusFilter;
    }).toList();

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header section
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 20.0, 16.0, 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Livestock Cases',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Manage health histories and requests',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle, size: 36, color: Color(0xFF185ADB)),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const NewCaseScreen()),
                    );
                  },
                ),
              ],
            ),
          ),

          // Filter Chips Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'Pending', 'Under Treatment', 'Resolved'].map((status) {
                  final isSelected = _statusFilter == status;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(status),
                      selected: isSelected,
                      selectedColor: theme.colorScheme.primary,
                      backgroundColor: Colors.grey[200],
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _statusFilter = status;
                          });
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Cases list view
          Expanded(
            child: filteredCases.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.assignment_turned_in_outlined, size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text(
                          'No cases found under $_statusFilter',
                          style: const TextStyle(color: Colors.grey, fontSize: 15),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredCases.length,
                    itemBuilder: (context, index) {
                      final item = filteredCases[index];
                      return _buildCaseCard(context, item, theme, appState);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaseCard(BuildContext context, LivestockCase item, ThemeData theme, AppState appState) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row with Animal type and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.pets, size: 18, color: theme.colorScheme.primary),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.animalType,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
                _buildStatusDropdown(context, item, appState),
              ],
            ),
            const SizedBox(height: 12),

            // Case Title
            Text(
              item.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),

            // Case Date
            Text(
              'Submitted on ${_formatDate(item.date)}',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
            const SizedBox(height: 8),

            // Description
            Text(
              item.description,
              style: TextStyle(color: Colors.grey[700], fontSize: 14),
            ),
            const SizedBox(height: 12),

            // Symptoms Wrap
            if (item.symptoms.isNotEmpty) ...[
              Wrap(
                spacing: 6.0,
                runSpacing: 4.0,
                children: item.symptoms.map((sym) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Text(
                      sym,
                      style: TextStyle(color: Colors.grey[800], fontSize: 11),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
            ],

            const Divider(),

            // Footer (Doctor Assignment)
            Row(
              children: [
                Icon(Icons.person_pin_rounded, size: 18, color: Colors.grey[600]),
                const SizedBox(width: 6),
                Text(
                  item.doctorName != null ? 'Assigned: ${item.doctorName}' : 'No doctor assigned',
                  style: TextStyle(
                    color: item.doctorName != null ? Colors.black87 : Colors.grey[600],
                    fontWeight: item.doctorName != null ? FontWeight.bold : FontWeight.normal,
                    fontSize: 13,
                  ),
                ),
                if (item.doctorName == null) ...[
                  const Spacer(),
                  TextButton.icon(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Assign Vet'),
                    onPressed: () {
                      _showAssignDoctorDialog(context, item, appState);
                    },
                  )
                ]
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusDropdown(BuildContext context, LivestockCase item, AppState appState) {
    Color chipColor;
    Color textColor;
    if (item.status == 'Resolved') {
      chipColor = Colors.green[50]!;
      textColor = Colors.green[800]!;
    } else if (item.status == 'Under Treatment') {
      chipColor = Colors.orange[50]!;
      textColor = Colors.orange[800]!;
    } else {
      chipColor = Colors.blue[50]!;
      textColor = Colors.blue[800]!;
    }

    return PopupMenuButton<String>(
      initialValue: item.status,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: chipColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Text(
              item.status,
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, color: textColor, size: 16),
          ],
        ),
      ),
      onSelected: (String status) {
        appState.updateCaseStatus(item.id, status);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Status updated to $status')),
        );
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        const PopupMenuItem<String>(value: 'Pending', child: Text('Pending')),
        const PopupMenuItem<String>(value: 'Under Treatment', child: Text('Under Treatment')),
        const PopupMenuItem<String>(value: 'Resolved', child: Text('Resolved')),
      ],
    );
  }

  void _showAssignDoctorDialog(BuildContext context, LivestockCase item, AppState appState) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Assign Vet Doctor'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: appState.doctors.length,
              itemBuilder: (BuildContext context, int index) {
                final doc = appState.doctors[index];
                return ListTile(
                  title: Text(doc.name),
                  subtitle: Text(doc.specialty),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () {
                    appState.assignDoctor(item.id, doc.name);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${doc.name} assigned to this case!')),
                    );
                  },
                );
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
