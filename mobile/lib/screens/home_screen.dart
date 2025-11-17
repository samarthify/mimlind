import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/resource_provider.dart';
import '../providers/auth_provider.dart';
import '../services/location_service.dart';
import '../models/resource.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_indicator.dart';
import 'resources/resource_detail_screen.dart';
import 'resources/create_resource_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GoogleMapController? _mapController;
  bool _isMapView = true;
  String? _selectedCategory;
  final LocationService _locationService = LocationService();
  LatLng? _userLocation;

  @override
  void initState() {
    super.initState();
    _initializeLocation();
    _loadResources();
  }

  Future<void> _initializeLocation() async {
    final location = await _locationService.getCurrentLocation();
    if (location != null && mounted) {
      setState(() {
        _userLocation = LatLng(location['latitude']!, location['longitude']!);
      });
      final resourceProvider =
          Provider.of<ResourceProvider>(context, listen: false);
      resourceProvider.setUserLocation(
        location['latitude']!,
        location['longitude']!,
      );
      await _locationService.updateUserLocation(
        latitude: location['latitude']!,
        longitude: location['longitude']!,
      );
    }
  }

  Future<void> _loadResources() async {
    final resourceProvider =
        Provider.of<ResourceProvider>(context, listen: false);
    await resourceProvider.fetchResources();
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    if (_userLocation != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(_userLocation!, 12),
      );
    }
  }

  Set<Marker> _buildMarkers(List<Resource> resources) {
    return resources.map((resource) {
      if (resource.location == null) return null;
      final lat = resource.location!.latitude;
      final lon = resource.location!.longitude;

      return Marker(
        markerId: MarkerId(resource.id ?? ''),
        position: LatLng(lat, lon),
        infoWindow: InfoWindow(
          title: resource.title,
          snippet: resource.category,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => ResourceDetailScreen(resource: resource),
              ),
            );
          },
        ),
      );
    }).whereType<Marker>().toSet();
  }

  @override
  Widget build(BuildContext context) {
    final resourceProvider = Provider.of<ResourceProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Resources'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Category filter
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                _buildCategoryChip('All', null),
                _buildCategoryChip('Food', 'food'),
                _buildCategoryChip('Clothing', 'clothing'),
                _buildCategoryChip('Household', 'household'),
              ],
            ),
          ),
          // View toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(
                  Icons.map,
                  color: _isMapView ? Colors.blue : Colors.grey,
                ),
                onPressed: () {
                  setState(() {
                    _isMapView = true;
                  });
                },
              ),
              IconButton(
                icon: Icon(
                  Icons.list,
                  color: !_isMapView ? Colors.blue : Colors.grey,
                ),
                onPressed: () {
                  setState(() {
                    _isMapView = false;
                  });
                },
              ),
            ],
          ),
          // Map or List view
          Expanded(
            child: resourceProvider.isLoading
                ? const LoadingIndicator(message: 'Loading resources...')
                : resourceProvider.error != null
                    ? _buildErrorView(resourceProvider.error!)
                    : _isMapView
                        ? _buildMapView(resourceProvider.resources)
                        : _buildListView(resourceProvider.resources),
          ),
        ],
      ),
      floatingActionButton: authProvider.user?.role == 'donor'
          ? FloatingActionButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const CreateResourceScreen(),
                  ),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildCategoryChip(String label, String? category) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedCategory = selected ? category : null;
          });
          final resourceProvider =
              Provider.of<ResourceProvider>(context, listen: false);
          resourceProvider.setSelectedCategory(_selectedCategory);
          resourceProvider.fetchResources();
        },
      ),
    );
  }

  Widget _buildMapView(List<Resource> resources) {
    if (_userLocation == null) {
      return const LoadingIndicator(message: 'Getting your location...');
    }

    if (resources.isEmpty) {
      return Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _userLocation!,
              zoom: 12,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
          ),
          const Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('No resources in this area'),
              ),
            ),
          ),
        ],
      );
    }

    return GoogleMap(
      onMapCreated: _onMapCreated,
      initialCameraPosition: CameraPosition(
        target: _userLocation!,
        zoom: 12,
      ),
      markers: _buildMarkers(resources),
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
    );
  }

  Widget _buildErrorView(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              'Error loading resources',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                final resourceProvider =
                    Provider.of<ResourceProvider>(context, listen: false);
                resourceProvider.clearError();
                resourceProvider.fetchResources();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListView(List<Resource> resources) {
    if (resources.isEmpty) {
      return const EmptyState(
        icon: Icons.inbox,
        title: 'No resources available',
        message: 'Check back later or create a new resource listing',
      );
    }

    return ListView.builder(
      itemCount: resources.length,
      itemBuilder: (context, index) {
        final resource = resources[index];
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
                if (resource.distance != null)
                  Text(
                    '${resource.distance!.toStringAsFixed(1)} km away',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
              ],
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ResourceDetailScreen(resource: resource),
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
}

