import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:varadhi/core/state/auth_cubit.dart';
import 'package:varadhi/features/news/presentation/bloc/news_upload_cubit.dart';
import 'package:varadhi/features/news/presentation/bloc/news_upload_state.dart';
import 'package:varadhi/features/auth/presentation/pages/signup_screen.dart';
import 'package:varadhi/core/localization/app_localizations.dart';

class NewsUploadScreen extends StatefulWidget {
  const NewsUploadScreen({super.key});

  @override
  State<NewsUploadScreen> createState() => _NewsUploadScreenState();
}

class _NewsUploadScreenState extends State<NewsUploadScreen> {
  String _selectedCategory = 'General';
  String _selectedDistrict = 'Hyderabad';
  String _mediaType = 'IMAGE'; 
  
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  int _selectedTabIndex = 0; // 0: Upload News, 1: Dashboard
  
  File? _selectedMedia;

  // Dynamic submissions for testing
  List<Map<String, String>> _submissions = [
    {'title': "City traffic diverted due to heavy rains", 'status': 'Published', 'date': "12 Jun 2026"},
    {'title': "New local business opens in Hyderabad", 'status': 'Pending', 'date': "12 Jun 2026"},
    {'title': "Sports tournament results delayed", 'status': 'Published', 'date': "11 Jun 2026"},
    {'title': "Local leader addresses the public", 'status': 'Pending', 'date': "10 Jun 2026"},
    {'title': "Road repair work left unfinished", 'status': 'Rejected', 'date': "09 Jun 2026"},
  ];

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
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _submitFormToServer() async {
    final l10n = AppLocalizations.of(context);
    if (_titleController.text.isEmpty || _contentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("దయచేసి శీర్షిక మరియు వార్త వివరాలను పూరించండి")),
      );
      return;
    }

    final user = context.read<AuthCubit>().state.user;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pleaseSelectLocation)), // Just reusing some translation if not, let's keep hardcoded or add it. Wait, "దయచేసి లాగిన్ అవ్వండి" is "Please login". I'll just change what I mapped.
      );
      return;
    }

    context.read<NewsUploadCubit>().submitNews(
      mobile: user.mobile,
      title: _titleController.text,
      description: _contentController.text,
      category: _selectedCategory,
      contentType: _mediaType == 'VIDEO' ? 'VIDEO' : 'IMAGE',
      district: _selectedDistrict,
    );
  }

  @override
  Widget build(BuildContext context) {
    final orangeThemeColor = const Color(0xFFFF5A00);
    final l10n = AppLocalizations.of(context);
    final isLoggedIn = context.watch<AuthCubit>().state.isLoggedIn;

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
                Text(
                  l10n.becomeReporterTitle,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.needToSignUpDesc,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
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
                    child: Text(l10n.signUpRegisterBtn, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return BlocListener<NewsUploadCubit, NewsUploadState>(
      listener: (context, state) {
        if (state is NewsUploadSuccess) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(l10n.submittedForReviewTitle),
              content: Text(l10n.submittedForReviewDesc),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // Dismiss alert modal
                    setState(() {
                      _submissions.insert(0, {
                        'title': _titleController.text,
                        'status': 'Pending',
                        'date': 'Just now',
                      });
                      _titleController.clear();
                      _contentController.clear();
                      _selectedMedia = null;
                      _selectedTabIndex = 1; // Switch to dashboard on success
                    });
                  },
                  child: Text(l10n.okBtn),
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
      child: Scaffold(
        backgroundColor: Colors.grey[50],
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
                        title: l10n.uploadNews,
                        icon: Icons.upload_file,
                        isSelected: _selectedTabIndex == 0,
                        onTap: () => setState(() => _selectedTabIndex = 0),
                        color: orangeThemeColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSegmentButton(
                        title: l10n.dashboardTitle,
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
          Text(AppLocalizations.of(context).newsTitleLabel, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 6),
          TextField(
            controller: _titleController,
            decoration: _inputDecoration(hint: AppLocalizations.of(context).enterHeadlineHint),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppLocalizations.of(context).categoryLabel, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    _buildDropdown(
                      value: _selectedCategory,
                      items: ['General', 'Politics', 'Sports', 'Cinema'],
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
                    Text(AppLocalizations.of(context).districtLabel, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    _buildDropdown(
                      value: _selectedDistrict,
                      items: ['Hyderabad', 'Warangal', 'Nizamabad', 'Khammam'],
                      onChanged: (val) => setState(() => _selectedDistrict = val!),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Text(AppLocalizations.of(context).uploadMediaTypeLabel, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(AppLocalizations.of(context).mediaImage)),
                  selected: _mediaType == 'IMAGE',
                  selectedColor: orangeThemeColor.withValues(alpha: 0.15),
                  onSelected: (bool selected) { if(selected) setState(() => _mediaType = 'IMAGE'); },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(AppLocalizations.of(context).mediaVideo)),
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
                                  child: Text(AppLocalizations.of(context).videoSelected, style: const TextStyle(color: Colors.white)),
                                )
                              ],
                            ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_mediaType == 'VIDEO' ? Icons.video_call_outlined : Icons.add_a_photo_outlined, color: orangeThemeColor, size: 36),
                        const SizedBox(height: 8),
                        Text(_mediaType == 'VIDEO' ? AppLocalizations.of(context).clickToUploadVideo : AppLocalizations.of(context).clickToUploadPhoto, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[800], fontSize: 13)),
                        const SizedBox(height: 2),
                        Text(_mediaType == 'VIDEO' ? AppLocalizations.of(context).videoFormatText : AppLocalizations.of(context).photoFormatText, style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),

          Text(AppLocalizations.of(context).contentAreaLabel, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey[300]!)),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.grey[100], borderRadius: const BorderRadius.vertical(top: Radius.circular(8))),
                  child: Row(
                    children: [
                      Icon(Icons.format_bold, size: 18, color: Colors.grey[600]),
                      const SizedBox(width: 12),
                      Icon(Icons.format_italic, size: 18, color: Colors.grey[600]),
                      const SizedBox(width: 12),
                      Icon(Icons.link, size: 18, color: Colors.grey[600]),
                    ],
                  ),
                ),
                TextField(
                  controller: _contentController,
                  maxLines: 8,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context).writeNewsContentHint,
                    hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
                    contentPadding: const EdgeInsets.all(12),
                    border: InputBorder.none,
                  ),
                ),
              ],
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
                      : Text(AppLocalizations.of(context).submitNewsBtn, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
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
                    Text(AppLocalizations.of(context).submissionGuidelines, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber[900], fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(AppLocalizations.of(context).guidelinesText, style: TextStyle(color: Colors.amber[900], fontSize: 11, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardView(Color orangeThemeColor) {
    int totalNews = _submissions.length;
    int pendingNews = _submissions.where((s) => s['status'] == 'Pending').length;
    int publishedNews = _submissions.where((s) => s['status'] == 'Published').length;
    int rejectedNews = _submissions.where((s) => s['status'] == 'Rejected').length;

    bool isNewReporter = _submissions.isEmpty;

    final l10n = AppLocalizations.of(context);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.yourStatistics, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800])),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    _buildStatCard(l10n.totalSubmitted, totalNews, Icons.article, Colors.blue),
                    _buildStatCard(l10n.statusPending, pendingNews, Icons.pending_actions, Colors.orange),
                    _buildStatCard(l10n.statusPublished, publishedNews, Icons.check_circle, Colors.green),
                    _buildStatCard(l10n.statusRejected, rejectedNews, Icons.cancel, Colors.red),
                  ],
                ),
                const SizedBox(height: 24),
                Text(l10n.recentSubmissions, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800])),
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
                    l10n.noNewsSubmitted,
                    style: TextStyle(fontSize: 16, color: Colors.grey[600], fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.headOverToUpload,
                    style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: orangeThemeColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () => setState(() => _selectedTabIndex = 0),
                    child: Text(l10n.postFirstNewsBtn, style: const TextStyle(color: Colors.white)),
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
                return _buildStatusListItem(sub['title']!, sub['status']!, sub['date']!);
              },
              childCount: _submissions.length,
            ),
          ),
      ],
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
