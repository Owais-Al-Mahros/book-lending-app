import 'package:flutter/material.dart';
import 'package:mobile/features/pages/profile_page/ui/logout_button.dart';
import 'package:mobile/models/user.dart';
import 'package:mobile/features/pages/profile_page/ui/profile_page.dart';

// الصفحة الرئيسية التي تستقبل كائن User
class ProfileTabPage extends StatelessWidget {
  final User user;

  const ProfileTabPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Page'),
        centerTitle: true,
        actions: const [LogoutButton()],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(
                  radius: 28,
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
                title: Text(
                  'Hello, ${user.name}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(user.phone ?? ''),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Quick Access Panel',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  Container(
                    width: 200,
                    height: 200,
                    child: MaterialButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const ProfilePage(),
                          ),
                        );
                      },
                      child: Icon(Icons.person, size: 36, color: Colors.blue),
                    ),
                  ),
                  _buildQuickCard(Icons.settings, 'Setting', Colors.teal),
                  _buildQuickCard(
                    Icons.notifications,
                    'Notification',
                    Colors.orange,
                  ),
                  _buildQuickCard(Icons.help_outline, 'Help', Colors.purple),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickCard(IconData icon, String title, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {},
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: color),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
