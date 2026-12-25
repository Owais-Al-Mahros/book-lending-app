import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile/features/pages/colors.dart';

// وين بتفتح الخريطة أول شي (هلق دمشق)
const _startPoint = LatLng(33.5138, 36.2765);

// رمز البلد اللي بتوصلوا عليه، مثلاً 'SY'. إذا فاضي بيقبل كل البلدان
const _deliveryCountry = '';

/// بترجع عنوان المكان اللي اختاره المستخدم، أو null إذا رجع بدون ما يختار
class MapPickerPage extends StatefulWidget {
  const MapPickerPage({super.key});

  @override
  State<MapPickerPage> createState() => _MapPickerPageState();
}

class _MapPickerPageState extends State<MapPickerPage> {
  final _mapController = MapController();
  final _searchController = TextEditingController();
  final _geocoding = Geocoding();
  bool _isLoading = false;

  @override
  void dispose() {
    _mapController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  // المستخدم كتب اسم مكان: مندوّر عليه ومنحرّك الخريطة لعنده
  Future<void> _search() async {
    final text = _searchController.text.trim();
    if (_isLoading || text.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final results = await _geocoding.locationFromAddress(text);
      if (!mounted) return;
      if (results.isEmpty) {
        _showMessage('Place not found');
      } else {
        final place = results.first;
        _mapController.move(LatLng(place.latitude, place.longitude), 16);
      }
    } catch (_) {
      _showMessage('Place not found. Check the name and your internet.');
    }
    if (mounted) setState(() => _isLoading = false);
  }

  // منحوّل النقطة اللي تحت الدبوس لعنوان، وإذا ما إلها عنوان منرفضها
  Future<void> _confirm() async {
    if (_isLoading) return;
    final point = _mapController.camera.center;
    setState(() => _isLoading = true);

    try {
      final places = await _geocoding.placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      );
      if (!mounted) return;
      final address = places.isEmpty ? null : _buildAddress(places.first);

      if (address == null) {
        _showMessage('No address here. Move the pin to a street.');
      } else if (_deliveryCountry.isNotEmpty &&
          places.first.isoCountryCode != _deliveryCountry) {
        _showMessage('We do not deliver to this country.');
      } else {
        final lat = point.latitude.toStringAsFixed(5);
        final lng = point.longitude.toStringAsFixed(5);
        Navigator.of(context).pop('$address ($lat, $lng)');
        return;
      }
    } catch (_) {
      _showMessage('Could not read this place. Try again.');
    }
    if (mounted) setState(() => _isLoading = false);
  }

  String? _buildAddress(Placemark place) {
    final city = [
      place.locality,
      place.subAdministrativeArea,
      place.administrativeArea
    ].where((p) => (p ?? '').isNotEmpty).firstOrNull;
    if (city == null) return null; // بحر أو صحرا

    // Set حتى ما يتكرر نفس الاسم مرتين
    final parts = {place.street, place.subLocality, city, place.country};
    return parts.where((p) => (p ?? '').isNotEmpty).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // بتبين خلفية المشروع المتدرجة
      appBar: AppBar(
        title: const Text(
          'Choose location',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: MyColors.basicColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      // مكانه هون حتى ما تغطيه رسائل الخطأ
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _confirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: MyColors.basicColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: Text(_isLoading ? 'Please wait...' : 'Confirm location'),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
                decoration: InputDecoration(
                  hintText: 'City, street...',
                  hintStyle: const TextStyle(color: MyColors.hintColor),
                  filled: true,
                  fillColor: Colors.white,
                  suffixIcon: IconButton(
                    onPressed: _search,
                    icon: const Icon(Icons.search, color: MyColors.basicColor),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: const MapOptions(
                      initialCenter: _startPoint,
                      initialZoom: 13,
                      minZoom: 3,
                      maxZoom: 18,
                      interactionOptions: InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.yourteam.mobile',
                      ),
                      SimpleAttributionLayer(
                        builder: (_) => const Text('© OpenStreetMap'),
                      ),
                    ],
                  ),
                  // الدبوس ثابت بالنص، والخريطة بتتحرك تحته
                  const IgnorePointer(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 44),
                      child: Icon(
                        Icons.location_on,
                        size: 48,
                        color: MyColors.basicColor,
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
}
