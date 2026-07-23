
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_cropper/image_cropper.dart';

import 'package:varadhi/features/auth/auth_controller.dart';
import 'package:varadhi/providers/profile_providers.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/theme/theme_cubit.dart';
import 'package:varadhi/core/state/locale_cubit.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  
  String _language = 'en';
  String _themeMode = 'light';
  double _fontSize = 15;
  
  XFile? _pickedFile;
  Uint8List? _pickedImageBytes;
  String? _currentImageUrl;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final authState = ref.read(authNotifierProvider);
    final user = authState.user;
    
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    
    _language = context.read<LocaleCubit>().state.languageCode;
    if (!['en', 'hi', 'te', 'ta', 'ar', 'ur'].contains(_language)) {
      _language = 'te';
    }
    
    _themeMode = context.read<ThemeCubit>().state.name;
    if (!['system', 'light', 'dark'].contains(_themeMode)) {
      _themeMode = 'light';
    }
    
    _fontSize = 15;
    _currentImageUrl = user?.profileImage;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Avatar',
            toolbarColor: AppColors.primary,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: 'Crop Avatar',
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
          ),
        ],
      );

      if (croppedFile != null) {
        final bytes = await croppedFile.readAsBytes();
        setState(() {
          // We wrap it back into an XFile to maintain the API expectations
          _pickedFile = XFile(croppedFile.path);
          _pickedImageBytes = bytes;
        });
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    final Map<String, dynamic> data = {
      'full_name': _nameCtrl.text.trim(),
      'preferred_language': _language,
      'theme': _themeMode,
      'font_size': _fontSize.round(),
    };

    if (_pickedFile != null && _pickedImageBytes != null) {
      data['profile_image_bytes'] = _pickedImageBytes;
      data['profile_image_name'] = _pickedFile!.name;
    }

    try {
      await ref.read(profileRepositoryProvider).updateProfile(data);
      await ref.read(authNotifierProvider.notifier).restoreSession();
      if (!mounted) return;
      
      // Apply globally
      context.read<ThemeCubit>().setThemeMode(_themeMode);
      context.read<LocaleCubit>().changeLanguage(Locale(_language));
      
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.errorMessage)),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  ImageProvider? _getAvatarImage() {
    if (_pickedImageBytes != null) {
      return MemoryImage(_pickedImageBytes!);
    }
    if (_currentImageUrl != null && _currentImageUrl!.isNotEmpty) {
      return CachedNetworkImageProvider(_currentImageUrl!);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Edit Profile'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    backgroundImage: _getAvatarImage(),
                    child: _getAvatarImage() == null
                        ? const Icon(Icons.person, size: 60, color: AppColors.primary)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: InkWell(
                      onTap: _pickImage,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            TextFormField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: 'Full Name',
                prefixIcon: const Icon(Icons.person_outline),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              validator: (value) => value == null || value.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 24),
            
            DropdownButtonFormField<String>(
              initialValue: _language,
              decoration: InputDecoration(
                labelText: 'Preferred Language',
                prefixIcon: const Icon(Icons.language),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: const [
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'hi', child: Text('Hindi')),
                DropdownMenuItem(value: 'te', child: Text('Telugu')),
                DropdownMenuItem(value: 'ta', child: Text('Tamil')),
                DropdownMenuItem(value: 'ar', child: Text('Arabic')),
                DropdownMenuItem(value: 'ur', child: Text('Urdu')),
              ],
              onChanged: (value) => setState(() => _language = value ?? _language),
            ),
            const SizedBox(height: 24),
            
            DropdownButtonFormField<String>(
              initialValue: _themeMode,
              decoration: InputDecoration(
                labelText: 'Theme',
                prefixIcon: const Icon(Icons.brightness_6),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: const [
                DropdownMenuItem(value: 'system', child: Text('System')),
                DropdownMenuItem(value: 'light', child: Text('Light')),
                DropdownMenuItem(value: 'dark', child: Text('Dark')),
              ],
              onChanged: (value) => setState(() => _themeMode = value ?? _themeMode),
            ),
            const SizedBox(height: 24),
            
            Text(
              'Font Size: ${_fontSize.round()}',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            Slider(
              value: _fontSize,
              min: 12,
              max: 24,
              divisions: 12,
              label: _fontSize.round().toString(),
              activeColor: AppColors.primary,
              onChanged: (value) => setState(() => _fontSize = value),
            ),
            const SizedBox(height: 32),
            
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Save Changes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
