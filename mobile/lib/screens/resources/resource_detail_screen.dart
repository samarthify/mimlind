import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/resource.dart';
import '../../providers/resource_provider.dart';
import '../../providers/auth_provider.dart';
import 'package:intl/intl.dart';

class ResourceDetailScreen extends StatelessWidget {
  final Resource resource;

  const ResourceDetailScreen({super.key, required this.resource});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isRecipient = authProvider.user?.role == 'recipient';
    final isAvailable = resource.status == 'available';
    final canClaim = isRecipient && isAvailable;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resource Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              resource.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Chip(
              label: Text(resource.category.toUpperCase()),
              backgroundColor: Colors.blue.shade100,
            ),
            const SizedBox(height: 16),
            Text(
              resource.description,
              style: const TextStyle(fontSize: 16),
            ),
            if (resource.quantity != null) ...[
              const SizedBox(height: 16),
              Text(
                'Quantity: ${resource.quantity}',
                style: const TextStyle(fontSize: 16),
              ),
            ],
            if (resource.expiryDate != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    'Expiry: ${DateFormat('MMM dd, yyyy').format(resource.expiryDate!)}',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ],
            if (resource.distance != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    '${resource.distance!.toStringAsFixed(1)} km away',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ],
            if (resource.location?.address != null) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      resource.location!.address!,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ],
            if (resource.donor != null) ...[
              const SizedBox(height: 24),
              const Divider(),
              const Text(
                'Donor Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (resource.donor!.name != null)
                Text('Name: ${resource.donor!.name}'),
              if (resource.donor!.phone != null)
                Text('Phone: ${resource.donor!.phone}'),
            ],
            if (resource.claimedBy != null) ...[
              const SizedBox(height: 16),
              const Divider(),
              const Text(
                'Claimed by',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(resource.claimedBy!.name ?? resource.claimedBy!.email ?? ''),
            ],
          ],
        ),
      ),
      bottomNavigationBar: canClaim
          ? Container(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: () => _handleClaim(context),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Claim Resource'),
              ),
            )
          : null,
    );
  }

  Future<void> _handleClaim(BuildContext context) async {
    final resourceProvider =
        Provider.of<ResourceProvider>(context, listen: false);
    final success = await resourceProvider.claimResource(resource.id!);

    if (context.mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Resource claimed successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resourceProvider.error ?? 'Failed to claim resource'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

