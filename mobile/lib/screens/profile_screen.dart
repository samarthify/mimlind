import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/resource_provider.dart';
import '../models/resource.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_indicator.dart';
import 'resources/resource_detail_screen.dart';
import 'auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedTab = 0; // 0: Profile, 1: My Listings, 2: My Claimed

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final resourceProvider =
        Provider.of<ResourceProvider>(context, listen: false);
    await resourceProvider.fetchMyListings();
    await resourceProvider.fetchMyClaimed();
  }

  Future<void> _handleLogout() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final resourceProvider = Provider.of<ResourceProvider>(context);
    final user = authProvider.user;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: _handleLogout,
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Profile'),
              Tab(text: 'My Listings'),
              Tab(text: 'My Claimed'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildProfileTab(user),
            _buildListingsTab(resourceProvider.myListings),
            _buildClaimedTab(resourceProvider.myClaimed),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTab(user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'User Information',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow('Email', user?.email ?? 'N/A'),
                  _buildInfoRow('Role', user?.role?.toUpperCase() ?? 'N/A'),
                  if (user?.name != null) _buildInfoRow('Name', user.name),
                  if (user?.phone != null) _buildInfoRow('Phone', user.phone),
                  if (user?.location?.address != null)
                    _buildInfoRow('Address', user.location.address),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildListingsTab(List<Resource> listings) {
    if (listings.isEmpty) {
      return const EmptyState(
        icon: Icons.add_circle_outline,
        title: 'No listings yet',
        message: 'Create your first resource listing to help others in your community',
      );
    }

    return ListView.builder(
      itemCount: listings.length,
      itemBuilder: (context, index) {
        final resource = listings[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: CircleAvatar(
              child: Icon(_getCategoryIcon(resource.category)),
            ),
            title: Text(resource.title),
            subtitle: Text(
              'Status: ${resource.status}',
              style: TextStyle(
                color: _getStatusColor(resource.status),
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: PopupMenuButton(
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'view',
                  child: Text('View'),
                ),
                if (resource.status == 'available')
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete'),
                  ),
              ],
              onSelected: (value) async {
                if (value == 'view') {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) =>
                          ResourceDetailScreen(resource: resource),
                    ),
                  );
                } else if (value == 'delete') {
                  final resourceProvider =
                      Provider.of<ResourceProvider>(context, listen: false);
                  final success =
                      await resourceProvider.deleteResource(resource.id!);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(success
                            ? 'Resource deleted'
                            : 'Failed to delete resource'),
                        backgroundColor:
                            success ? Colors.green : Colors.red,
                      ),
                    );
                  }
                }
              },
            ),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      ResourceDetailScreen(resource: resource),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildClaimedTab(List<Resource> claimed) {
    if (claimed.isEmpty) {
      return const EmptyState(
        icon: Icons.shopping_cart_outlined,
        title: 'No claimed resources yet',
        message: 'Browse available resources and claim items you need',
      );
    }

    return ListView.builder(
      itemCount: claimed.length,
      itemBuilder: (context, index) {
        final resource = claimed[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: CircleAvatar(
              child: Icon(_getCategoryIcon(resource.category)),
            ),
            title: Text(resource.title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(resource.description),
                if (resource.donor != null)
                  Text(
                    'Donor: ${resource.donor!.name ?? resource.donor!.email}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
              ],
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      ResourceDetailScreen(resource: resource),
                ),
              );
            },
          ),
        );
      },
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'food':
        return Icons.restaurant;
      case 'clothing':
        return Icons.checkroom;
      case 'household':
        return Icons.home;
      default:
        return Icons.category;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'available':
        return Colors.green;
      case 'claimed':
        return Colors.orange;
      case 'completed':
        return Colors.grey;
      default:
        return Colors.black;
    }
  }
}

