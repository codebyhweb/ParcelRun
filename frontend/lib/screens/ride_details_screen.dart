import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';

class RideDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> ride;

  const RideDetailsScreen({super.key, required this.ride});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0A4196);
    final status = ride['status'] ?? 'unknown';
    final isCompleted = status == 'completed';
    final isCancelled = status == 'cancelled' || status == 'canceled';

    final driver = ride['driver'];
    String driverName = ride['driver_name'] ?? 'No Driver Assigned';
    String carInfo = 'No Vehicle Details';

    if (driver != null) {
      if (driver is Map) {
        final first = driver['first_name'] ?? driver['name'] ?? '';
        final last = driver['last_name'] ?? '';
        driverName = "$first $last".trim();
        if (driverName.isEmpty) driverName = 'Driver';

        // Try to get vehicle info from driver profile or directly
        final profile = driver['driver'] ?? {};
        if (profile['make'] != null) {
          carInfo =
              "${profile['make']} ${profile['model']} • ${profile['license_plate'] ?? ''}";
        } else if (ride['vehicle_info'] != null) {
          carInfo = ride['vehicle_info'];
        }
      }
    }

    final pickup = LatLng(
      double.tryParse(ride['pickup_lat']?.toString() ?? '0') ?? 0,
      double.tryParse(ride['pickup_lng']?.toString() ?? '0') ?? 0,
    );
    final destination = LatLng(
      double.tryParse(ride['destination_lat']?.toString() ?? '0') ?? 0,
      double.tryParse(ride['destination_lng']?.toString() ?? '0') ?? 0,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Ride Details',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Static Map View
            SizedBox(
              height: 200,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: pickup,
                  initialZoom: 13.0,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.none,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://mt{s}.google.com/vt/lyrs=m&hl=en&gl=NG&x={x}&y={y}&z={z}',
                    subdomains: const ['0', '1', '2', '3'],
                    tileProvider: NetworkTileProvider(
                      headers: {
                        'User-Agent':
                            'Mozilla/5.0 (iPhone; CPU iPhone OS 16_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.6 Mobile/15E148 Safari/604.1',
                        'Accept':
                            'image/webp,image/apng,image/svg+xml,image/*,*/*;q=0.8',
                      },
                    ),
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: pickup,
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.green,
                          size: 30,
                        ),
                      ),
                      Marker(
                        point: destination,
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Fare',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '₦${ride['fare'] ?? '0.00'}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color:
                              (isCompleted
                                      ? Colors.green
                                      : (isCancelled
                                            ? Colors.red
                                            : primaryColor))
                                  .withAlpha(20),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          status.toUpperCase(),
                          style: GoogleFonts.plusJakartaSans(
                            color: isCompleted
                                ? Colors.green
                                : (isCancelled ? Colors.red : primaryColor),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Divider(height: 50),

                  _infoSection(
                    'Pickup Location',
                    ride['pickup_name'] ?? 'Unknown',
                    Icons.radio_button_checked,
                    Colors.green,
                  ),
                  const SizedBox(height: 20),
                  _infoSection(
                    'Destination',
                    ride['destination_name'] ?? 'Unknown',
                    Icons.location_on,
                    Colors.red,
                  ),

                  const Divider(height: 50),

                  _sectionTitle('DRIVER INFO'),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 25,
                        backgroundColor: Colors.grey,
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      const SizedBox(width: 15),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            driverName,
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            carInfo,
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),
                  _sectionTitle('TRANSACTION DETAILS'),
                  const SizedBox(height: 15),
                  _detailRow(
                    'Date',
                    ride['created_at']?.toString().substring(0, 10) ??
                        'Unknown',
                  ),
                  _detailRow(
                    'Payment Method',
                    (ride['payment_method'] ?? 'Wallet')
                        .toString()
                        .toUpperCase(),
                  ),
                  _detailRow('Ride ID', '#${ride['id'] ?? 'N/A'}'),

                  const SizedBox(height: 50),

                  if (status == 'searching' ||
                      status == 'pending' ||
                      status == 'accepted')
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: Text(
                          'BACK TO DASHBOARD',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Colors.grey,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _infoSection(
    String label,
    String value,
    IconData icon,
    Color iconColor,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
