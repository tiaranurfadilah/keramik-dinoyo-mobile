import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';

class MapPreview extends StatelessWidget {
  const MapPreview({
    super.key,
    required this.location,
    this.onOpenDirections,
    this.height = 140,
  });

  static const _dinoyoCenter = LatLng(-7.9411924, 112.6097023);

  final String location;
  final VoidCallback? onOpenDirections;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          children: [
            const GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _dinoyoCenter,
                zoom: 15,
              ),
              mapType: MapType.normal,
              scrollGesturesEnabled: true,
              zoomGesturesEnabled: true,
              compassEnabled: true,
              mapToolbarEnabled: false,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              rotateGesturesEnabled: false,
              tiltGesturesEnabled: false,
            ),
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 250),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x26000000),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.place,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.sans(size: 12, weight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (onOpenDirections != null)
              Positioned(
                right: 8,
                bottom: 8,
                child: FilledButton.icon(
                  onPressed: onOpenDirections,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    minimumSize: const Size(0, 40),
                    elevation: 2,
                  ),
                  icon: const Icon(Icons.directions, size: 18),
                  label: Text(
                    'Rute',
                    style: AppText.sans(size: 12, weight: FontWeight.w800),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
