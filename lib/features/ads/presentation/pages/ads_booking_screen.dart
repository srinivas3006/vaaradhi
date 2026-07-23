import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:varadhi/providers/ads_providers.dart';
import 'package:varadhi/features/auth/auth_controller.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';

class AdsBookingScreen extends ConsumerStatefulWidget {
  const AdsBookingScreen({super.key});

  @override
  ConsumerState<AdsBookingScreen> createState() => _AdsBookingScreenState();
}

class _AdsBookingScreenState extends ConsumerState<AdsBookingScreen> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _areas = [];
  String _adType = 'local';
  String? _selectedAreaId;
  int _durationDays = 7;
  String? _quotedPrice;

  final _businessNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAreas();
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadAreas() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(adsRepositoryProvider);
      final areas = await repo.getAreas();
      if (mounted) {
        setState(() {
          _areas = areas;
          if (areas.isNotEmpty) _selectedAreaId = areas.first['id']?.toString();
        });
        _fetchPricing();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.errorMessage)));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchPricing() async {
    if (_adType == 'local' && _selectedAreaId == null) return;
    try {
      final repo = ref.read(adsRepositoryProvider);
      final pricing = await repo.getPricing(
        adType: _adType,
        areaId: _adType == 'local' ? _selectedAreaId : null,
        durationDays: _durationDays,
      );
      if (mounted) setState(() => _quotedPrice = '${pricing['price']} ${pricing['currency']}');
    } catch (_) {
      if (mounted) setState(() => _quotedPrice = 'Custom Quote Needed');
    }
  }

  Future<void> _bookAd() async {
    final user = ref.read(authNotifierProvider).user;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please log in')));
      return;
    }
    if (_businessNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter business name')));
      return;
    }

    final phone = _phoneController.text.trim();
    final cleanPhone = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    final phoneRegExp = RegExp(r'^\+?[0-9]{10,12}$');
    if (cleanPhone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter phone number')));
      return;
    }
    if (cleanPhone.length < 10 || !phoneRegExp.hasMatch(cleanPhone)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid 10-digit phone number')));
      return;
    }

    _submitAdBookingToBackend();
  }

  Future<void> _submitAdBookingToBackend() async {
    final user = ref.read(authNotifierProvider).user;
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(adsRepositoryProvider);
      final resp = await repo.submitAdBooking(
        advertiserName: user?.name ?? 'Advertiser',
        phone: _phoneController.text.trim(),
        businessName: _businessNameController.text.trim(),
        adType: _adType,
        areaId: _adType == 'local' ? _selectedAreaId : null,
        durationDays: _durationDays,
        message: _messageController.text.trim(),
      );
      
      if (resp['whatsapp_url'] != null && resp['whatsapp_url'].toString().isNotEmpty) {
        final uri = Uri.parse(resp['whatsapp_url']);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ad booking submitted successfully!')));
        Navigator.pop(context);
      }
    } catch (e) {
      final err = e.errorMessage;
      if (mounted) {
        if (err.contains('pricing not found') || err.contains('404')) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pricing for this ad duration is not set up on backend yet. Please contact support for custom quotes.'),
              duration: Duration(seconds: 4),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Advertisement')),
      body: _isLoading && _areas.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _adType,
                    decoration: const InputDecoration(labelText: 'Ad Type', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'local', child: Text('Local Area Ad')),
                      DropdownMenuItem(value: 'main', child: Text('Global App Ad')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _adType = val;
                          if (val == 'main') _selectedAreaId = null;
                        });
                        _fetchPricing();
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  if (_adType == 'local') ...[
                    DropdownButtonFormField<String>(
                      initialValue: _selectedAreaId,
                      decoration: const InputDecoration(labelText: 'Select Area', border: OutlineInputBorder()),
                      items: _areas.map((a) => DropdownMenuItem<String>(
                        value: a['id']?.toString(), 
                        child: Text(a['name']?.toString() ?? 'Unknown'),
                      )).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedAreaId = val);
                          _fetchPricing();
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                  DropdownButtonFormField<int>(
                    initialValue: _durationDays,
                    decoration: const InputDecoration(labelText: 'Duration (Days)', border: OutlineInputBorder()),
                    items: [7, 15, 30].map((d) => DropdownMenuItem(value: d, child: Text('$d Days'))).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _durationDays = val);
                        _fetchPricing();
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _businessNameController,
                    decoration: const InputDecoration(labelText: 'Business Name', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _messageController,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Message / Requirements', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 24),
                  if (_quotedPrice != null)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                      child: Text('Quoted Price: $_quotedPrice', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary), textAlign: TextAlign.center),
                    ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _bookAd,
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Book Ad & Chat on WhatsApp', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ],
              ),
            ),
    );
  }
}
