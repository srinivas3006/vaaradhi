import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import 'package:varadhi/core/state/location_cubit.dart';
import 'package:varadhi/core/state/auth_cubit.dart';
import 'package:varadhi/core/services/location_service.dart';
import 'package:varadhi/features/auth/data/models/location_request.dart';

class LocationSelectionSheet extends StatefulWidget {
  final VoidCallback? onLocationSelected;

  const LocationSelectionSheet({
    super.key,
    this.onLocationSelected,
  });

  static Future<void> show(BuildContext context, {VoidCallback? onLocationSelected, bool isDismissible = true}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: isDismissible,
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return LocationSelectionSheet(onLocationSelected: onLocationSelected);
          },
        );
      },
    );
  }

  @override
  State<LocationSelectionSheet> createState() => _LocationSelectionSheetState();
}

class _LocationSelectionSheetState extends State<LocationSelectionSheet> {
  bool _isDetecting = false;

  Future<void> _detectMyLocation(BuildContext context) async {
    setState(() => _isDetecting = true);
    final locationCubit = context.read<LocationCubit>();
    final authCubit = context.read<AuthCubit>();
    
    try {
      final locStatus = await Permission.location.request();
      if (locStatus.isGranted) {
        final locService = GetIt.instance<LocationService>();
        final pos = await locService.getCurrentLocation();
        if (pos != null) {
          final locData = await locService.reverseGeocode(pos);
          if (locData != null) {
            await locService.saveManualLocation(locData);
            
            final city = locData['city'] ?? '';
            final stateName = locData['state'] ?? '';
            final district = locData['district'] ?? '';
            final country = locData['country'] ?? '';
            
            if (city.isNotEmpty) {
              await locationCubit.setFullLocation(
                city: city,
                stateName: stateName,
                district: district,
                country: country,
              );
            }
            
            if (authCubit.state.isLoggedIn) {
              final request = LocationRequest(
                lat: pos.latitude,
                lon: pos.longitude,
                city: city,
                state: stateName,
                country: country,
                district: district,
              );
              await authCubit.authRepository.updateLocation(request);
            }
            
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Location updated to: $city')),
              );
              widget.onLocationSelected?.call();
              Navigator.pop(context);
            }
          } else {
            _showError('Could not determine your city.');
          }
        } else {
          _showError('Could not fetch location. Is GPS enabled?');
        }
      } else {
        _showError('Location permission denied.');
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      if (mounted) setState(() => _isDetecting = false);
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localizations = AppLocalizations.of(context);
    final locationState = context.watch<LocationCubit>().state;
    final authCubit = context.read<AuthCubit>();
    final currentLoc = locationState.selectedLocation;

    return Column(
      children: [
        const SizedBox(height: 12),
        // Handle bar
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.textSecondary.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          localizations.selectLocation,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.textDark : AppColors.textPrimary,
              ),
        ),
        const SizedBox(height: 8),
        
        // Active display of currently selected location (Requirement 4)
        if (currentLoc != null && currentLoc.isNotEmpty) ...[
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Currently Selected: ',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.textDark : AppColors.textPrimary,
                  ),
                ),
                Text(
                  currentLoc,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'No Location Selected',
              style: TextStyle(
                color: isDark ? AppColors.textSecondary : Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
        ],
        
        const Divider(),
        
        // List of items
        Expanded(
          child: ListView.builder(
            itemCount: LocationCubit.availableLocations.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                // "Detect My Location" option
                return ListTile(
                  leading: _isDetecting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.breaking),
                        )
                      : const Icon(Icons.my_location, color: AppColors.breaking),
                  title: const Text(
                    'Detect My Location',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.breaking,
                    ),
                  ),
                  onTap: _isDetecting ? null : () => _detectMyLocation(context),
                );
              }
              
              final city = LocationCubit.availableLocations[index - 1];
              final isSelected = currentLoc == city; // Requirement 4: Highlighting existing location
              
              return ListTile(
                leading: Icon(
                  Icons.location_city,
                  color: isSelected ? AppColors.primary : (isDark ? Colors.white54 : Colors.black45),
                ),
                title: Text(
                  city,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? AppColors.primary : (isDark ? AppColors.textDark : AppColors.textPrimary),
                  ),
                ),
                trailing: isSelected
                    ? const Icon(Icons.check_circle, color: AppColors.primary)
                    : null,
                tileColor: isSelected
                    ? AppColors.primary.withValues(alpha: 0.05)
                    : null,
                onTap: () async {
                  await context.read<LocationCubit>().setLocation(city);
                  
                  if (authCubit.state.isLoggedIn) {
                    try {
                      final request = LocationRequest(
                        lat: 0.0,
                        lon: 0.0,
                        city: city,
                        state: "Telangana / AP",
                        country: "India",
                        district: city,
                      );
                      await authCubit.authRepository.updateLocation(request);
                    } catch (e) {
                      debugPrint("Failed to update location on backend: $e");
                    }
                  }
                  
                  if (context.mounted) {
                    widget.onLocationSelected?.call();
                    Navigator.pop(context);
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
