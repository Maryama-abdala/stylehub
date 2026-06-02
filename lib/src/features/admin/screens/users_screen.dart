import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../admin/admin_provider.dart';
import '../../admin/widgets/admin_drawer.dart';

class UsersScreen extends StatefulWidget {
  static const String routeName = '/admin/users';
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Provider.of<AdminProvider>(context, listen: false).loadUsers(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final admin = Provider.of<AdminProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      drawer: const AdminDrawer(currentSection: AdminDrawerSection.users),
      body: admin.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => admin.loadUsers(),
              child: admin.users.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(24),
                      children: const [
                        SizedBox(height: 120),
                        Center(child: Text('No users found')),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: admin.users.length,
                      itemBuilder: (_, index) {
                        final user = admin.users[index];
                        final name = (user['full_name'] as String?)?.trim();
                        final email = (user['email'] as String?)?.trim() ?? '';
                        final role = (user['role'] as String?)?.trim() ?? '';
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: ListTile(
                            leading: const Icon(Icons.person_outline),
                            title: Text(
                              name == null || name.isEmpty ? email : name,
                            ),
                            subtitle: Text(
                              [
                                if (name != null && name.isNotEmpty) email,
                                if (role.isNotEmpty) 'Role: $role',
                              ].join('\n'),
                            ),
                            isThreeLine: name != null && name.isNotEmpty,
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
