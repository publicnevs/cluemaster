
import 'package:clue_master/data/models/hunt.dart';
import 'package:flutter/material.dart';

class GeofenceDetailScreen extends StatelessWidget {
  final GeofenceTrigger geofence;

  const GeofenceDetailScreen({Key? key, required this.geofence}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Geofence Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ID: ${geofence.id}', style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: 16),
            Text('Latitude: ${geofence.latitude}'),
            Text('Longitude: ${geofence.longitude}'),
            Text('Radius: ${geofence.radius}m'),
            if (geofence.rewardItemId != null)
              Text('Reward Item ID: ${geofence.rewardItemId}'),
          ],
        ),
      ),
    );
  }
}
