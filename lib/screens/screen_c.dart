import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HashtagTextEditingController extends TextEditingController {
  final TextStyle? hashtagStyle;
  final TextStyle? normalStyle;

  HashtagTextEditingController({
    String? text,
    this.hashtagStyle,
    this.normalStyle,
  }) : super(text: text);

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final List<TextSpan> children = [];
    final RegExp hashtagRegExp = RegExp(r'#\w+');
    final String text = this.text;

    int lastMatchEnd = 0;

    for (final Match match in hashtagRegExp.allMatches(text)) {
      if (match.start > lastMatchEnd) {
        children.add(TextSpan(
          text: text.substring(lastMatchEnd, match.start),
          style: normalStyle ?? style,
        ));
      }

      children.add(TextSpan(
        text: match.group(0),
        style: hashtagStyle ??
            const TextStyle(color: Color(0xFF6366F1), fontWeight: FontWeight.bold),
      ));

      lastMatchEnd = match.end;
    }

    if (lastMatchEnd < text.length) {
      children.add(TextSpan(
        text: text.substring(lastMatchEnd),
        style: normalStyle ?? style,
      ));
    }

    return TextSpan(style: style, children: children);
  }
}

class ScreenC extends StatefulWidget {
  const ScreenC({super.key});

  @override
  State<ScreenC> createState() => _ScreenCState();
}

class _ScreenCState extends State<ScreenC> with SingleTickerProviderStateMixin {
  final HashtagTextEditingController _phraseController = HashtagTextEditingController(
    hashtagStyle: const TextStyle(
      color: Color(0xFF6366F1),
      fontWeight: FontWeight.bold,
    ),
  );
  final TextEditingController _hashtagsController = TextEditingController();

  Set<String> _extractedHashtags = {};
  Set<String> _manualHashtags = {};
  bool _isUpdatingHashtags = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _phraseController.addListener(_extractHashtags);
    _hashtagsController.addListener(_trackManualHashtags);

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  void _extractHashtags() {
    final RegExp hashtagRegExp = RegExp(r'#\w+');
    final matches = hashtagRegExp.allMatches(_phraseController.text);

    _extractedHashtags = {};
    for (final match in matches) {
      _extractedHashtags.add(match.group(0)!);
    }

    _updateHashtagsField();
  }

  void _trackManualHashtags() {
    if (_isUpdatingHashtags) return;

    final RegExp hashtagRegExp = RegExp(r'#\w+');
    final matches = hashtagRegExp.allMatches(_hashtagsController.text);

    final Set<String> currentHashtags = {};
    for (final match in matches) {
      currentHashtags.add(match.group(0)!);
    }

    _manualHashtags = currentHashtags.difference(_extractedHashtags);
  }

  void _updateHashtagsField() {
    final Set<String> allHashtags = {..._extractedHashtags, ..._manualHashtags};
    final hashtagsText = allHashtags.join(' ');

    if (_hashtagsController.text != hashtagsText) {
      _isUpdatingHashtags = true;
      _hashtagsController.text = hashtagsText;
      _isUpdatingHashtags = false;
    }
  }

  @override
  void dispose() {
    _phraseController.removeListener(_extractHashtags);
    _hashtagsController.removeListener(_trackManualHashtags);
    _phraseController.dispose();
    _hashtagsController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    final phrase = _phraseController.text;
    final hashtags = _hashtagsController.text;

    context.go('/b', extra: {
      'phrase': phrase,
      'hashtags': hashtags,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.go('/b'),
        ),
        title: const Text('Screen C'),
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
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF6366F1).withAlpha(26),
                      const Color(0xFF8B5CF6).withAlpha(13),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF6366F1).withAlpha(51),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withAlpha(51),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.lightbulb_outline_rounded,
                        color: Color(0xFF6366F1),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pro Tip',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF6366F1),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Type #hashtags in your phrase and they will be automatically extracted!',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Phrase Input Card
              _buildInputCard(
                icon: Icons.format_quote_rounded,
                iconColor: const Color(0xFF6366F1),
                title: 'Your Phrase',
                subtitle: 'Enter your text with hashtags',
                child: TextFormField(
                  controller: _phraseController,
                  maxLines: 4,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                  ),
                  decoration: InputDecoration(
                    hintText: 'e.g., Loving this beautiful #sunset at the #beach',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 14,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Hashtags Input Card
              _buildInputCard(
                icon: Icons.tag_rounded,
                iconColor: const Color(0xFF10B981),
                title: 'Hashtags',
                subtitle: 'Auto-extracted + add your own',
                child: TextFormField(
                  controller: _hashtagsController,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: Color(0xFF6366F1),
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: '#hashtag1 #hashtag2 #hashtag3',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                    ),
                    filled: true,
                    fillColor: const Color(0xFF10B981).withAlpha(13),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: const Color(0xFF10B981).withAlpha(77)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF10B981), width: 2),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Submit Button
              Container(
                width: double.infinity,
                height: 56,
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
                  onPressed: _onSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        color: Colors.white,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Submit & Move to Screen B',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required Widget child,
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
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
