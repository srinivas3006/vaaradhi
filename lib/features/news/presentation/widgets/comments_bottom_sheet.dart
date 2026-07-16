import 'package:flutter/material.dart';
import 'package:varadhi/core/localization/app_localizations.dart';

class CommentsBottomSheet extends StatefulWidget {
  const CommentsBottomSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CommentsBottomSheet(),
    );
  }

  @override
  State<CommentsBottomSheet> createState() => _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends State<CommentsBottomSheet> {
  bool _isPopularSelected = true;

  final List<Map<String, dynamic>> _dummyComments = [
    {
      "id": 69,
      "user": "rehanamd935",
      "location": "Mulugu (D)",
      "text": "ట్రంప్ ఒక్కడు పోతే అంత సెట్",
      "time": "1m ago",
      "likes": 0,
      "isLiked": false,
    },
    {
      "id": 70,
      "user": "gymshrab",
      "location": "hyderabad",
      "text": "ట్రంప్ ఒక్కడు పోతే అంత సెట్",
      "time": "1m ago",
      "likes": 1,
      "isLiked": true,
    },
    {
      "id": 71,
      "user": "rehanamd935",
      "location": "Mulugu (D)",
      "text": "ట్రంప్ ఒక్కడు పోతే అంత సెట్",
      "time": "1m ago",
      "likes": 0,
      "isLiked": false,
    },
    {
      "id": 72,
      "user": "rehanamd935",
      "location": "Mulugu (D)",
      "text": "ట్రంప్ ఒక్కడు పోతే అంత సెట్",
      "time": "1m ago",
      "likes": 0,
      "isLiked": false,
    },
    {
      "id": 73,
      "user": "rehanamd935",
      "location": "Mulugu (D)",
      "text": "ట్రంప్ ఒక్కడు పోతే అంత సెట్",
      "time": "1m ago",
      "likes": 0,
      "isLiked": false,
    },
  ];

  final List<String> _emojis = ['😀', 'GIF', '😂', '❤️', '😍', '🤣', '😊', '🔥', '👍'];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final bgColor = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF3F4F6); // Match Figma pale grey
    final cardColor = isDark ? const Color(0xFF2C2C2E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Top Bar (Back button)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Color(0xFFD95A2B), size: 28),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    const Icon(Icons.chat_bubble_outline, color: Color(0xFFD95A2B), size: 28),
                    const SizedBox(width: 8),
                    Text(
                      "${l10n.discussion} (420)",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const Spacer(),
                    // Segmented Control
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          _buildSegmentButton(l10n.sortNewest, !_isPopularSelected, isDark),
                          _buildSegmentButton(l10n.sortPopular, _isPopularSelected, isDark),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Comments List
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: _dummyComments.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final comment = _dummyComments[index];
                    return _buildCommentCard(comment, cardColor, isDark);
                  },
                ),
              ),

              // Bottom Input Area
              Container(
                color: bgColor,
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                  top: 12,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Emojis Row
                    SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _emojis.length,
                        itemBuilder: (context, index) {
                          final emoji = _emojis[index];
                          if (emoji == 'GIF') {
                            return Padding(
                              padding: const EdgeInsets.only(right: 16),
                              child: Center(
                                child: Text(
                                  "GIF",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                                  ),
                                ),
                              ),
                            );
                          }
                          return Padding(
                            padding: const EdgeInsets.only(right: 16),
                            child: Center(
                              child: Text(emoji, style: const TextStyle(fontSize: 24)),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Input Field
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE5E7EB),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      decoration: InputDecoration(
                                        hintText: l10n.typeCommentHint,
                                        border: InputBorder.none,
                                        hintStyle: TextStyle(
                                          color: isDark ? Colors.grey[400] : Colors.grey[500],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    "Aa",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Color(0xFFD95A2B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            height: 48,
                            width: 48,
                            decoration: const BoxDecoration(
                              color: Color(0xFFD95A2B), // Orange
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.send, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSegmentButton(String title, bool isSelected, bool isDark) {
    final l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () {
        setState(() {
          _isPopularSelected = title == l10n.sortPopular;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFF6D00) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : (isDark ? Colors.grey[400] : Colors.grey[600]),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildCommentCard(Map<String, dynamic> comment, Color cardColor, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9), // Pale Green
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                "${comment['id']}",
                style: const TextStyle(
                  color: Color(0xFF2E7D32), // Dark Green
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row (Name + Time)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      comment['user'],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    Text(
                      comment['time'],
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[500],
                      ),
                    ),
                  ],
                ),
                // Location
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 14, color: isDark ? Colors.grey[400] : Colors.grey[500]),
                    const SizedBox(width: 2),
                    Text(
                      comment['location'],
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[500],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Comment Text
                Text(
                  comment['text'],
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                // Bottom Action Row
                Row(
                  children: [
                    const Icon(Icons.reply, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(AppLocalizations.of(context).actionReply, style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500)),
                    const SizedBox(width: 16),
                    const Icon(Icons.copy, size: 14, color: Colors.grey),
                    const SizedBox(width: 16),
                    const Icon(Icons.error_outline, size: 14, color: Colors.grey),
                    const Spacer(),
                    Icon(
                      comment['isLiked'] ? Icons.favorite : Icons.favorite_border,
                      size: 16,
                      color: comment['isLiked'] ? const Color(0xFFFF6D00) : Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "${comment['likes']}",
                      style: TextStyle(
                        color: comment['isLiked'] ? const Color(0xFFFF6D00) : Colors.grey,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
