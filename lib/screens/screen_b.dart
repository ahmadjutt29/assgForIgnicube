import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ScreenB extends StatelessWidget {
  final String? phrase;
  final String? hashtags;

  const ScreenB({
    super.key,
    this.phrase,
    this.hashtags,
  });

  // Build TextSpan with hashtags highlighted
  TextSpan _buildHighlightedText(String text, {double fontSize = 16}) {
    final List<TextSpan> children = [];
    final RegExp hashtagRegExp = RegExp(r'#\w+');

    int lastMatchEnd = 0;

    for (final Match match in hashtagRegExp.allMatches(text)) {
      // Add text before the hashtag
      if (match.start > lastMatchEnd) {
        children.add(TextSpan(
          text: text.substring(lastMatchEnd, match.start),
          style: TextStyle(
            color: Colors.grey.shade800,
            fontSize: fontSize,
            height: 1.5,
          ),
        ));
      }

      // Add the hashtag with gradient-like styling
      children.add(TextSpan(
        text: match.group(0),
        style: TextStyle(
          color: const Color(0xFF6366F1),
          fontWeight: FontWeight.w600,
          fontSize: fontSize,
          height: 1.5,
        ),
      ));

      lastMatchEnd = match.end;
    }

    // Add any remaining text after the last hashtag
    if (lastMatchEnd < text.length) {
      children.add(TextSpan(
        text: text.substring(lastMatchEnd),
        style: TextStyle(
          color: Colors.grey.shade800,
          fontSize: fontSize,
          height: 1.5,
        ),
      ));
    }

    return TextSpan(children: children);
  }

  @override
  Widget build(BuildContext context) {
    final hasData = phrase != null && phrase!.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.go('/a', extra: {'showCongratulations': true}),
        ),
        title: const Text('Screen B'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF6366F1),
                Color(0xFF8B5CF6),
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header section
            if (!hasData) ...[
              _buildEmptyState(context),
            ] else ...[
              _buildDataCard(
                context,
                icon: Icons.format_quote_rounded,
                title: 'Your Phrase',
                content: phrase!,
                gradientColors: [
                  const Color(0xFF6366F1).withAlpha(26),
                  const Color(0xFF8B5CF6).withAlpha(13),
                ],
              ),
              const SizedBox(height: 20),
              _buildDataCard(
                context,
                icon: Icons.tag_rounded,
                title: 'Extracted Hashtags',
                content: hashtags ?? '',
                gradientColors: [
                  const Color(0xFF10B981).withAlpha(26),
                  const Color(0xFF34D399).withAlpha(13),
                ],
                iconColor: const Color(0xFF10B981),
              ),
              const SizedBox(height: 32),
            ],
            // Create New Button
            Center(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withAlpha(102),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () => context.go('/c'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    minimumSize: const Size(220, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        hasData ? 'Move to Screen C' : 'Move to Screen C',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      margin: const EdgeInsets.only(bottom: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1).withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.tag_rounded,
              size: 48,
              color: Color(0xFF6366F1),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No Hashtags Yet',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first phrase and\ngenerate hashtags automatically!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade600,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String content,
    required List<Color> gradientColors,
    Color iconColor = const Color(0xFF6366F1),
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconColor.withAlpha(26),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: RichText(
              text: _buildHighlightedText(content, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
