import 'package:flutter/material.dart';

class NewsUploadScreen extends StatefulWidget {
  const NewsUploadScreen({Key? key}) : super(key: key);

  @override
  State<NewsUploadScreen> createState() => _NewsUploadScreenState();
}

class _NewsUploadScreenState extends State<NewsUploadScreen> {
  String _selectedCategory = 'General';
  String _selectedDistrict = 'Hyderabad';
  String _mediaType = 'IMAGE'; // Target parameter flag tracking media output channel types
  
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _submitFormToServer() {
    if (_titleController.text.isEmpty || _contentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("దయచేసి శీర్షిక మరియు వార్త వివరాలను పూరించండి")),
      );
      return;
    }

    // Backend Execution mapping description payload
    final submissionPayload = {
      "title": _titleController.text,
      "content": _contentController.text,
      "category": _selectedCategory,
      "district": _selectedDistrict,
      "target_section": _mediaType == 'VIDEO' ? 'REELS' : 'NEWS_FEED',
      "status": "pending", // Ensure status is pending
      "audio_generation": "AUTOMATIC_API_TRIGGERED" // Audio conversion is automatically run downstream
    };

    debugPrint("Publishing Content Payload to Backend Endpoint: $submissionPayload");
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Submitted for review"),
        content: const Text("మీ వార్త సమీక్షకు పంపబడింది."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Dismiss alert modal context frame
              Navigator.pop(context); // Exit configuration workspace back to dashboard
            },
            child: const Text("సరే"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orangeThemeColor = const Color(0xFFFF5A00);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Varadhi వారధి", style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(30),
          child: Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Upload News", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text("Fill in the details below to submit a local report.", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Title Input Area ("శీర్షిక నైపుణ్యం")
            const Text("News Title", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            TextField(
              controller: _titleController,
              decoration: _inputDecoration(hint: "Enter headline..."),
            ),
            const SizedBox(height: 16),

            // 2. Twin Dropdown Parameter Selection Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Category", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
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
                      const Text("District", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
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

            // 3. Multi-Channel Media Target Selection Tool
            const Text("Upload Media Type", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text("Image (Standard News Feed)")),
                    selected: _mediaType == 'IMAGE',
                    selectedColor: orangeThemeColor.withValues(alpha: 0.15),
                    onSelected: (bool selected) { if(selected) setState(() => _mediaType = 'IMAGE'); },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text("Video (Pushes to Reels)")),
                    selected: _mediaType == 'VIDEO',
                    selectedColor: orangeThemeColor.withValues(alpha: 0.15),
                    onSelected: (bool selected) { if(selected) setState(() => _mediaType = 'VIDEO'); },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 4. Dotted Media Drag-And-Drop Context Area
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 36),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: orangeThemeColor.withValues(alpha: 0.3), style: BorderStyle.values[1], width: 1.5), // Simulated Dotted Vector outline border mapping
              ),
              child: Column(
                children: [
                  Icon(_mediaType == 'VIDEO' ? Icons.video_call_outlined : Icons.add_a_photo_outlined, color: orangeThemeColor, size: 36),
                  const SizedBox(height: 8),
                  Text(_mediaType == 'VIDEO' ? "Click to upload video file" : "Click to upload photo", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[800], fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(_mediaType == 'VIDEO' ? "MP4, MOV up to 50MB (Reels integration)" : "PNG, JPG up to 10MB", style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 5. Large Rich-Text Area Editor Input Block
            const Text("Content Area", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey[300]!)),
              child: Column(
                children: [
                  // Simulated mini formatting ribbon row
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
                    decoration: const InputDecoration(
                      hintText: "Write the news content here in detail...",
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                      contentPadding: EdgeInsets.all(12),
                      border: InputBorder.none,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 6. Orange Submit Form Action Navigation Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: orangeThemeColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _submitFormToServer,
                icon: const Text("వార్తను పంపండి", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                label: const Icon(Icons.send, color: Colors.white, size: 18),
              ),
            ),
            const SizedBox(height: 24),

            // 7. Context Guidelines Information Card Banner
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
