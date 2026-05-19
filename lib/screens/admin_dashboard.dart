import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:controle_cpa/providers/auth_provider.dart';
import 'package:controle_cpa/services/firebase/firestore_service.dart';
import 'package:controle_cpa/services/firebase/notification_service.dart';
import 'package:controle_cpa/shared/models/operator.dart';
import 'package:controle_cpa/shared/models/app.dart';
import 'package:controle_cpa/shared/models/session.dart';
import 'package:controle_cpa/shared/models/notification_model.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  late FirestoreService _firestore;
  late NotificationService _notificationService;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _firestore = FirestoreService();
    _notificationService = NotificationService();
    _notificationService.initializeNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _handleLogout(context),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedTab,
        children: [
          _buildOperatorsTab(),
          _buildAppsTab(),
          _buildSessionsTab(),
          _buildNotificationsTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTab,
        onTap: (index) {
          setState(() => _selectedTab = index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Operators'),
          BottomNavigationBarItem(icon: Icon(Icons.apps), label: 'Apps'),
          BottomNavigationBarItem(
            icon: Icon(Icons.play_circle),
            label: 'Sessions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
        ],
      ),
    );
  }

  Widget _buildOperatorsTab() {
    return StreamBuilder<List<Operator>>(
      stream: _firestore.watchAllOperators(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                Text('Error: ${snapshot.error}'),
              ],
            ),
          );
        }

        final operators = snapshot.data ?? [];
        if (operators.isEmpty) {
          return const Center(child: Text('No operators registered'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Operators (${operators.length})',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${operators.where((op) => op.status == OperatorStatus.active).length} Active',
                    style: TextStyle(color: Colors.green.shade900),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...operators.map((operator) => _buildOperatorCard(operator)),
          ],
        );
      },
    );
  }

  Widget _buildOperatorCard(Operator operator) {
    final statusColor = operator.status == OperatorStatus.active
        ? Colors.green
        : operator.status == OperatorStatus.inactive
        ? Colors.grey
        : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        operator.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        operator.email,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    operator.status.name.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.phone, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Text(
                  operator.contact,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppsTab() {
    return StreamBuilder<List<App>>(
      stream: _firestore.watchAllApps(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final apps = snapshot.data ?? [];
        if (apps.isEmpty) {
          return const Center(child: Text('No apps registered'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Apps (${apps.length})',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...apps.map((app) => _buildAppCard(app)),
          ],
        );
      },
    );
  }

  Widget _buildAppCard(App app) {
    final statusColor = app.status == AppStatus.published
        ? Colors.green
        : app.status == AppStatus.draft
        ? Colors.orange
        : Colors.grey;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        app.description,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    app.status.name.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionsTab() {
    return StreamBuilder<List<Session>>(
      stream: _firestore.watchAllSessions(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final sessions = snapshot.data ?? [];
        final activeSessions = sessions
            .where((s) => s.state == SessionState.running)
            .toList();

        if (sessions.isEmpty) {
          return const Center(child: Text('No sessions'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sessions (${sessions.length})',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${activeSessions.length} Active',
                    style: TextStyle(color: Colors.blue.shade900),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...sessions.map((session) => _buildSessionCard(session)),
          ],
        );
      },
    );
  }

  Widget _buildSessionCard(Session session) {
    final isActive = session.state == SessionState.running;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Session ${session.id.substring(0, 8)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'App: ${session.appId.substring(0, 8)}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isActive ? Colors.green.shade100 : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                session.state.name.toUpperCase(),
                style: TextStyle(
                  color: isActive
                      ? Colors.green.shade900
                      : Colors.grey.shade900,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsTab() {
    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.currentUser?.uid ?? '';

    return StreamBuilder<List<NotificationModel>>(
      stream: _firestore.watchNotificationsByUser(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final notifications = snapshot.data ?? [];
        if (notifications.isEmpty) {
          return const Center(child: Text('No notifications'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Notifications',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...notifications.map((notif) => _buildNotificationTile(notif)),
          ],
        );
      },
    );
  }

  Widget _buildNotificationTile(NotificationModel notification) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: notification.read ? Colors.white : Colors.blue.shade50,
      child: ListTile(
        leading: Icon(
          _getNotificationIcon(notification.type),
          color: Colors.deepPurple,
        ),
        title: Text(notification.payload['title'] ?? 'Notification'),
        subtitle: Text(
          notification.payload['message'] ?? '',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: !notification.read
            ? Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(6),
                ),
              )
            : null,
        onTap: () {
          if (!notification.read) {
            _firestore.markNotificationAsRead(notification.id);
          }
        },
      ),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'app_upload':
        return Icons.cloud_upload;
      case 'session_start':
        return Icons.play_circle;
      case 'session_end':
        return Icons.stop_circle;
      case 'operator_joined':
        return Icons.person_add;
      default:
        return Icons.notifications;
    }
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthProvider>().signOut();
            },
            child: const Text('Sign Out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
