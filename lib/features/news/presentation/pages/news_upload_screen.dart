import 'dart:io';
import 'package:flutter/material.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:varadhi/features/auth/auth_controller.dart';
import 'package:varadhi/features/news/presentation/bloc/news_upload_cubit.dart';
import 'package:varadhi/features/news/presentation/bloc/news_upload_state.dart';
import 'package:varadhi/features/auth/presentation/pages/signup_screen.dart';
import 'package:varadhi/core/services/location_service.dart';
import 'package:varadhi/providers/core_providers.dart';
import 'package:varadhi/providers/ugc_providers.dart';

class NewsUploadScreen extends ConsumerStatefulWidget {
  const NewsUploadScreen({super.key});

  @override
  ConsumerState<NewsUploadScreen> createState() => _NewsUploadScreenState();
}

class _NewsUploadScreenState extends ConsumerState<NewsUploadScreen> {
  String _selectedCategory = 'General';
  List<String> _categories = ['General', 'Politics', 'Sports', 'Cinema'];
  String _mediaType = 'IMAGE'; 
  
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  bool _isOtpSent = false;
  bool _isOtpVerified = false;

  int _selectedTabIndex = 0; // 0: Upload News, 1: Dashboard
  
  File? _selectedMedia;


  bool _isLoadingDashboard = true;
  Map<String, dynamic>? _dashboardData;
  List<dynamic> _submissions = [];
  String? _dashboardError;

  Future<void> _pickMedia() async {
    // Request storage permissions
    await [Permission.storage, Permission.photos, Permission.videos].request();
    
    final ImagePicker picker = ImagePicker();
    final XFile? file = _mediaType == 'VIDEO' 
        ? await picker.pickVideo(source: ImageSource.gallery)
        : await picker.pickImage(source: ImageSource.gallery);
        
    if (file != null) {
      setState(() {
        _selectedMedia = File(file.path);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    _fetchDashboard();
  }

  Future<void> _fetchDashboard() async {
    final authState = ref.read(authNotifierProvider);
    if (authState.status != AuthStatus.authenticated) return;
    setState(() {
      _isLoadingDashboard = true;
      _dashboardError = null;
    });
    try {
      final ugc = ref.read(ugcRemoteProvider);
      final dashResp = await ugc.fetchReporterDashboard();
      final subsResp = await ugc.fetchReporterSubmissions();
      final dashData = dashResp.data;
      final subsData = subsResp.data;
      if (mounted) {
        setState(() {
          _dashboardData = dashData['data'];
          _submissions = subsData['data'] ?? subsData['results'] ?? [];
          _isLoadingDashboard = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _dashboardError = e.errorMessage;
          _isLoadingDashboard = false;
        });
      }
    }
  }

  Future<void> _fetchCategories() async {
    try {
      final api = ref.read(apiClientProvider);
      final res = await api.dio.get('/categories/');
      if (res.data != null && res.data['data'] != null) {
        final List<dynamic> catData = res.data['data'];
        catData.sort((a, b) {
          final sortA = a['sort_order'] is int ? a['sort_order'] as int : int.tryParse(a['sort_order']?.toString() ?? '0') ?? 0;
          final sortB = b['sort_order'] is int ? b['sort_order'] as int : int.tryParse(b['sort_order']?.toString() ?? '0') ?? 0;
          return sortA.compareTo(sortB);
        });
        setState(() {
          _categories = catData.map((e) => e['name'].toString()).toList();
          if (_categories.isNotEmpty && !_categories.contains(_selectedCategory)) {
            _selectedCategory = _categories.first;
          }
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _districtController.dispose();
    _mobileController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _submitFormToServer() async {
    if (_titleController.text.isEmpty || _contentController.text.isEmpty || _districtController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("దయచేసి శీర్షిక, జిల్లా మరియు వార్త వివరాలను పూరించండి")),
      );
      return;
    }

    if (_mobileController.text.trim().length != 10 || !_isOtpVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verify your 10-digit mobile number before submitting.')),
      );
      return;
    }

    final authState = ref.read(authNotifierProvider);
    final user = authState.user;
    if (user == null || authState.status != AuthStatus.authenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("దయచేసి లాగిన్ అవ్వండి")),
      );
      return;
    }

    double lat = 0.0;
    double lon = 0.0;
    try {
      final loc = await LocationService().getCurrentLocation();
      if (!mounted) return;
      if (loc != null) {
        lat = loc.latitude;
        lon = loc.longitude;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Location is required to submit news.")),
        );
        return;
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to fetch location.")),
      );
      return;
    }

    if (!mounted) return;
    context.read<NewsUploadCubit>().submitNews(
      mobile: _mobileController.text.trim(),
      title: _titleController.text,
      description: _contentController.text,
      category: _selectedCategory,
      contentType: _mediaType == 'VIDEO' ? 'VIDEO' : 'IMAGE',
      district: _districtController.text,
      locationLat: lat,
      locationLon: lon,
      mediaPath: _selectedMedia?.path,
    );
  }

  @override
  Widget build(BuildContext context) {
    final orangeThemeColor = const Color(0xFFFF5A00);
    final authState = ref.watch(authNotifierProvider);
    final isLoggedIn = authState.status == AuthStatus.authenticated;

    if (!isLoggedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text("Varadhi వారధి", style: TextStyle(fontWeight: FontWeight.bold))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.campaign, size: 80, color: Color(0xFFFF5A00)),
                const SizedBox(height: 24),
                const Text(
                  "Become a Reporter",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Text(
                  "You need to sign up to post local news and earn rewards.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: orangeThemeColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SignUpScreen()),
                      );
                    },
                    child: const Text("Sign Up / Register", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return MultiBlocListener(
      listeners: [
        BlocListener<NewsUploadCubit, NewsUploadState>(
          listener: (context, state) {
            if (state is NewsUploadSuccess) {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Submitted for review"),
                  content: const Text("మీ వార్త సమీక్షకు పంపబడింది."),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context); // Dismiss alert modal
                        setState(() {
                          _fetchDashboard();
                          _titleController.clear();
                          _contentController.clear();
                          _selectedMedia = null;
                          _selectedTabIndex = 1; // Switch to dashboard on success
                        });
                      },
                      child: const Text("సరే"),
                    )
                  ],
                ),
              );
            } else if (state is NewsUploadError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Error: ${state.message}")),
              );
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: const Text("Reporter Space", style: TextStyle(fontWeight: FontWeight.bold)),
          elevation: 0,
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Premium Header Toggle
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                color: Colors.white,
                child: Row(
                  children: [
                    Expanded(
                      child: _buildSegmentButton(
                        title: "Upload News",
                        icon: Icons.upload_file,
                        isSelected: _selectedTabIndex == 0,
                        onTap: () => setState(() => _selectedTabIndex = 0),
                        color: orangeThemeColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSegmentButton(
                        title: "Dashboard",
                        icon: Icons.dashboard,
                        isSelected: _selectedTabIndex == 1,
                        onTap: () => setState(() => _selectedTabIndex = 1),
                        color: orangeThemeColor,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _selectedTabIndex == 0 ? _buildUploadNewsView(orangeThemeColor) : _buildDashboardView(orangeThemeColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentButton({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required Color color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? color : Colors.grey[300]!),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: isSelected ? Colors.white : Colors.grey[600]),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadNewsView(Color orangeThemeColor) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("News Title", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 6),
          TextField(
            controller: _titleController,
            decoration: _inputDecoration(hint: "Enter headline..."),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Category", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    _buildDropdown(
                      value: _categories.contains(_selectedCategory) ? _selectedCategory : (_categories.isNotEmpty ? _categories.first : 'General'),
                      items: _categories.isNotEmpty ? _categories : ['General'],
                      onChanged: (val) => setState(() => _selectedCategory = val!),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("District", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _districtController,
                      decoration: _inputDecoration(hint: "Enter district"),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          const Text("Mobile Verification (Required)", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _mobileController,
                  decoration: _inputDecoration(hint: "10-digit Mobile No"),
                  keyboardType: TextInputType.phone,
                  enabled: !_isOtpVerified,
                ),
              ),
              const SizedBox(width: 8),
              if (!_isOtpSent && !_isOtpVerified)
                ElevatedButton(
                  onPressed: () async {
                    if (_mobileController.text.length != 10) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Enter a valid 10-digit mobile number.")));
                      return;
                    }
                    await context.read<NewsUploadCubit>().sendOtp(_mobileController.text);
                    if (!mounted) return;
                    setState(() {
                      _isOtpSent = true;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("OTP Sent!")));
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: orangeThemeColor),
                  child: const Text("Send OTP", style: TextStyle(color: Colors.white)),
                ),
            ],
          ),
          if (_isOtpSent && !_isOtpVerified) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _otpController,
                    decoration: _inputDecoration(hint: "Enter OTP"),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      await context.read<NewsUploadCubit>().verifyOtp(_mobileController.text, _otpController.text);
                      if (!mounted) return;
                      setState(() {
                        _isOtpVerified = true;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("OTP Verified!")));
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invalid OTP.")));
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  child: const Text("Verify", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ],
          if (_isOtpVerified) ...[
            const SizedBox(height: 6),
            const Text("Mobile Verified ✅", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          ],
          const SizedBox(height: 16),

          const Text("Upload Media Type", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text("Image")),
                  selected: _mediaType == 'IMAGE',
                  selectedColor: orangeThemeColor.withValues(alpha: 0.15),
                  onSelected: (bool selected) { if(selected) setState(() => _mediaType = 'IMAGE'); },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text("Video")),
                  selected: _mediaType == 'VIDEO',
                  selectedColor: orangeThemeColor.withValues(alpha: 0.15),
                  onSelected: (bool selected) { if(selected) setState(() => _mediaType = 'VIDEO'); },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          InkWell(
            onTap: _pickMedia,
            child: Container(
              width: double.infinity,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: orangeThemeColor.withValues(alpha: 0.3), style: BorderStyle.values[1], width: 1.5),
              ),
              child: _selectedMedia != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _mediaType == 'IMAGE' 
                          ? Image.file(_selectedMedia!, fit: BoxFit.cover)
                          : Stack(
                              alignment: Alignment.center,
                              fit: StackFit.expand,
                              children: [
                                Container(color: Colors.black87),
                                const Icon(Icons.play_circle_fill, color: Colors.white, size: 50),
                                Positioned(
                                  bottom: 8,
                                  child: Text("Video Selected", style: const TextStyle(color: Colors.white)),
                                )
                              ],
                            ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_mediaType == 'VIDEO' ? Icons.video_call_outlined : Icons.add_a_photo_outlined, color: orangeThemeColor, size: 36),
                        const SizedBox(height: 8),
                        Text(_mediaType == 'VIDEO' ? "Click to upload video file" : "Click to upload photo", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[800], fontSize: 13)),
                        const SizedBox(height: 2),
                        Text(_mediaType == 'VIDEO' ? "MP4, MOV up to 50MB" : "PNG, JPG up to 10MB", style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),

          const Text("Content Area", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey[300]!)),
            child: TextField(
              controller: _contentController,
              maxLines: 8,
              decoration: const InputDecoration(
                hintText: "Write the news content here in detail...",
                hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                contentPadding: EdgeInsets.all(12),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 24),

          BlocBuilder<NewsUploadCubit, NewsUploadState>(
            builder: (context, state) {
              final isSubmitting = state is NewsUploadSubmitting;
              return SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orangeThemeColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: isSubmitting ? null : _submitFormToServer,
                  icon: isSubmitting 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("Submit News", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  label: isSubmitting 
                      ? const SizedBox.shrink()
                      : const Icon(Icons.send, color: Colors.white, size: 18),
                ),
              );
            },
          ),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.amber[50], borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.amber[200]!)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.amber[900]),
                    const SizedBox(width: 6),
                    Text("Submission Guidelines", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber[900], fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 6),
                Text("⚠️ News will be published after admin approval\n• Ensure the news is verified and accurate.\n• Avoid using provocative or biased language.\n• Upload high-quality media for better visibility.", style: TextStyle(color: Colors.amber[900], fontSize: 11, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardView(Color orangeThemeColor) {
    if (_isLoadingDashboard) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF5A00)),
      );
    }

    if (_dashboardError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                "Error loading dashboard: $_dashboardError",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchDashboard,
                style: ElevatedButton.styleFrom(backgroundColor: orangeThemeColor),
                child: const Text("Retry", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    int totalNews = _dashboardData?['total_submissions'] ?? _submissions.length;
    int pendingNews = _dashboardData?['pending_count'] ?? _submissions.where((s) => s['status']?.toString().toUpperCase() == 'PENDING').length;
    int publishedNews = (_dashboardData?['approved_count'] ?? 0) + (_dashboardData?['published_count'] ?? 0);
    if (publishedNews == 0) {
      publishedNews = _submissions.where((s) {
        final stat = s['status']?.toString().toUpperCase();
        return stat == 'PUBLISHED' || stat == 'APPROVED';
      }).length;
    }
    
    int rejectedNews = _dashboardData?['rejected_count'] ?? 0;
    if (rejectedNews == 0) {
      rejectedNews = _submissions.where((s) => s['status']?.toString().toUpperCase() == 'REJECTED').length;
    }

    // Infer rejected if not provided explicitly but totals mismatch
    if (rejectedNews == 0 && totalNews > (pendingNews + publishedNews)) {
      rejectedNews = totalNews - pendingNews - publishedNews;
    }

    bool isNewReporter = _submissions.isEmpty;

    return RefreshIndicator(
      onRefresh: _fetchDashboard,
      color: orangeThemeColor,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Your Statistics", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800])),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: [
                      _buildStatCard("Total Submitted", totalNews, Icons.article, Colors.blue),
                      _buildStatCard("Pending", pendingNews, Icons.pending_actions, Colors.orange),
                      _buildStatCard("Published", publishedNews, Icons.check_circle, Colors.green),
                      _buildStatCard("Rejected", rejectedNews, Icons.cancel, Colors.red),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text("Recent Submissions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800])),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          if (isNewReporter)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.newspaper, size: 80, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    Text(
                      "You haven't submitted any news yet.",
                      style: TextStyle(fontSize: 16, color: Colors.grey[600], fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Head over to 'Upload News' to get started!",
                      style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: orangeThemeColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () => setState(() => _selectedTabIndex = 0),
                      child: const Text("Post your first news", style: TextStyle(color: Colors.white)),
                    )
                  ],
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final sub = _submissions[index];
                  final title = sub['title'] ?? 'Untitled';
                  
                  // Normalize status display string
                  String statusStr = sub['status']?.toString() ?? 'PENDING';
                  if (statusStr.toUpperCase() == 'PUBLISHED' || statusStr.toUpperCase() == 'APPROVED') {
                    statusStr = 'Published';
                  } else if (statusStr.toUpperCase() == 'PENDING') {
                    statusStr = 'Pending';
                  } else if (statusStr.toUpperCase() == 'REJECTED') {
                    statusStr = 'Rejected';
                  }
                  
                  final date = sub['created_at'] != null && sub['created_at'].toString().length >= 10
                      ? sub['created_at'].toString().substring(0, 10)
                      : (sub['created_at']?.toString() ?? '');
                      
                  return _buildStatusListItem(title, statusStr, date);
                },
                childCount: _submissions.length,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, int count, IconData icon, MaterialColor color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.shade100),
        boxShadow: [
          BoxShadow(color: color.shade50.withValues(alpha: 0.5), blurRadius: 8, offset: const Offset(0, 4)),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color.shade700),
                ),
              )
            ],
          ),
          Text(
            title,
            style: TextStyle(color: Colors.grey[700], fontSize: 13, fontWeight: FontWeight.w600),
          )
        ],
      ),
    );
  }

  Widget _buildStatusListItem(String title, String status, String date) {
    Color statusColor;
    Color statusBgColor;
    if (status == 'Published') {
      statusColor = Colors.green[700]!;
      statusBgColor = Colors.green[50]!;
    } else if (status == 'Pending') {
      statusColor = Colors.orange[800]!;
      statusBgColor = Colors.orange[50]!;
    } else {
      statusColor = Colors.red[700]!;
      statusBgColor = Colors.red[50]!;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 6),
                Text(date, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11),
            ),
          )
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
      fillColor: Colors.white,
      filled: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey[300]!)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
    );
  }

  Widget _buildDropdown({required String value, required List<String> items, required ValueChanged<String?> onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.grey[300]!)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: items.map((String val) => DropdownMenuItem<String>(value: val, child: Text(val, style: const TextStyle(fontSize: 13)))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
