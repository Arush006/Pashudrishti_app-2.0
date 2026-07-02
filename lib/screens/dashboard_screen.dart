import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import 'new_case_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final theme = Theme.of(context);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            Text(
              'welcome, ${appState.profile != null && appState.profile!.name.isNotEmpty ? appState.profile!.name.split(" ")[0] : 'User'}',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Track your animal health and connect with expert veterinarians',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),

            // Horizontal scrolling status cards
            SizedBox(
              height: 120,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                children: [
                  _buildMetricCard(
                    title: 'Farm Size',
                    value: appState.profile?.farmSize ?? 'N/A',
                    color: Colors.blue[50]!,
                    textColor: Colors.blue[800]!,
                    icon: Icons.landscape_outlined,
                  ),
                  _buildMetricCard(
                    title: 'Total Animals',
                    value: '${appState.profile?.totalAnimals ?? 0}',
                    color: Colors.green[50]!,
                    textColor: Colors.green[800]!,
                    icon: Icons.pets_outlined,
                  ),
                  _buildMetricCard(
                    title: 'Primary Animals',
                    value: appState.profile?.primaryAnimals ?? 'N/A',
                    color: Colors.purple[50]!,
                    textColor: Colors.purple[800]!,
                    icon: Icons.grass_outlined,
                  ),
                  _buildMetricCard(
                    title: 'Experience',
                    value: appState.profile?.experience ?? 'N/A',
                    color: Colors.orange[50]!,
                    textColor: Colors.orange[800]!,
                    icon: Icons.work_outline_rounded,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // My Cases Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.assignment_outlined, size: 28, color: theme.colorScheme.primary),
                        const SizedBox(width: 8),
                        const Text(
                          'My Cases',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            appState.setTabIndex(1);
                          },
                          child: const Text('View All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (appState.cases.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 20.0),
                          child: Text(
                            'No active cases registered yet.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: appState.cases.length > 2 ? 2 : appState.cases.length,
                        separatorBuilder: (context, index) => const Divider(height: 24),
                        itemBuilder: (context, index) {
                          final item = appState.cases[index];
                          return Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  item.animalType == 'Cow' ? Icons.pets : Icons.circle_outlined,
                                  color: theme.colorScheme.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.description,
                                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildStatusChip(item.status),
                            ],
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Quick Actions Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Submit New Case Button
                    _buildActionButton(
                      label: 'Submit New Case',
                      icon: Icons.add,
                      backgroundColor: theme.colorScheme.primary,
                      textColor: Colors.white,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const NewCaseScreen()),
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // Find Nearby Doctors Button
                    _buildActionButton(
                      label: 'Find Nearby Doctors',
                      icon: Icons.local_hospital_outlined,
                      backgroundColor: Colors.green[600]!,
                      textColor: Colors.white,
                      onPressed: () {
                        appState.setTabIndex(3);
                      },
                    ),
                    const SizedBox(height: 12),

                    // Upload Report Button
                    _buildActionButton(
                      label: 'Upload Report',
                      icon: Icons.cloud_upload_outlined,
                      backgroundColor: Colors.white,
                      textColor: Colors.black87,
                      borderSide: const BorderSide(color: Colors.grey),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Report upload functionality coming soon!')),
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // AI Assistant Button
                    _buildActionButton(
                      label: 'AI Assistant',
                      icon: Icons.flash_on,
                      backgroundColor: const Color(0xFF00ACC1),
                      textColor: Colors.white,
                      onPressed: () {
                        appState.setTabIndex(2);
                      },
                    ),
                    const SizedBox(height: 12),

                    // Profile Button
                    _buildActionButton(
                      label: 'Profile',
                      icon: Icons.person_outline,
                      backgroundColor: Colors.white,
                      textColor: theme.colorScheme.primary,
                      borderSide: BorderSide(color: theme.colorScheme.primary),
                      onPressed: () {
                        appState.setTabIndex(4);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required Color color,
    required Color textColor,
    required IconData icon,
  }) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: textColor, size: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: textColor.withOpacity(0.7), fontSize: 12, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color bg;
    Color text;
    if (status == 'Resolved') {
      bg = Colors.green[50]!;
      text = Colors.green[800]!;
    } else if (status == 'Under Treatment') {
      bg = Colors.orange[50]!;
      text = Colors.orange[800]!;
    } else {
      bg = Colors.blue[50]!;
      text = Colors.blue[800]!;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: TextStyle(color: text, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color backgroundColor,
    required Color textColor,
    BorderSide? borderSide,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          side: borderSide,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: backgroundColor != Colors.white ? 1 : 0,
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
