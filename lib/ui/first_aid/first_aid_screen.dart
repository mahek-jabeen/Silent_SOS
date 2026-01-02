import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../widgets/custom_app_bar.dart';

class FirstAidScreen extends StatefulWidget {
  const FirstAidScreen({super.key});

  @override
  State<FirstAidScreen> createState() => _FirstAidScreenState();
}

class _FirstAidScreenState extends State<FirstAidScreen>
    with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isDarkMode = false;
  bool _isListening = false;
  bool _isTyping = false;

  late AnimationController _voiceAnimationController;
  late Animation<double> _voiceAnimation;

  final List<ChatMessage> _messages = [
    ChatMessage(
      text:
          "Hello! I'm your AI First Aid Assistant. I can help you with emergency situations, provide step-by-step guidance, and answer medical questions. What do you need help with?",
      isUser: false,
      timestamp: DateTime.now(),
    ),
  ];

  final List<EmergencyGuide> _offlineGuides = [
    EmergencyGuide(
      title: "CPR (Cardiopulmonary Resuscitation)",
      category: "Cardiac Emergency",
      steps: [
        "Check for responsiveness - tap shoulders and shout",
        "Call emergency services (911) immediately",
        "Position victim on back, kneel beside them",
        "Place heel of one hand on center of chest",
        "Place other hand on top, interlock fingers",
        "Press down 2 inches at rate of 100-120 compressions per minute",
        "Continue until help arrives or victim responds",
      ],
      visualSteps: [
        "Hands positioned on center of chest",
        "Compression depth: 2 inches",
        "Rate: 100-120 per minute",
      ],
    ),
    EmergencyGuide(
      title: "Bleeding Control",
      category: "Trauma",
      steps: [
        "Apply direct pressure with clean cloth or bandage",
        "Elevate injured area above heart level",
        "Apply pressure for at least 5 minutes",
        "If bleeding continues, apply additional dressings",
        "Do not remove original dressing",
        "Seek medical attention if bleeding doesn't stop",
      ],
      visualSteps: [
        "Direct pressure application",
        "Elevation technique",
        "Proper bandaging method",
      ],
    ),
    EmergencyGuide(
      title: "Stroke Recognition (FAST)",
      category: "Neurological Emergency",
      steps: [
        "F - Face: Ask person to smile, check if one side droops",
        "A - Arms: Ask person to raise both arms, check if one drifts down",
        "S - Speech: Ask person to repeat simple phrase, check for slurred speech",
        "T - Time: If any of these signs are present, call emergency services immediately",
        "Note the time when symptoms first appeared",
        "Keep person calm and comfortable",
      ],
      visualSteps: [
        "Facial droop recognition",
        "Arm drift test",
        "Speech assessment",
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _voiceAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _voiceAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
          parent: _voiceAnimationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _voiceAnimationController.dispose();
    super.dispose();
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _isTyping = true;
    });

    _messageController.clear();
    _scrollToBottom();

    // Simulate AI response
    _simulateAIResponse(text);
  }

  void _simulateAIResponse(String userMessage) {
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;

      String response = _generateAIResponse(userMessage);

      setState(() {
        _messages.add(ChatMessage(
          text: response,
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isTyping = false;
      });

      _scrollToBottom();
    });
  }

  String _generateAIResponse(String userMessage) {
    final message = userMessage.toLowerCase();

    if (message.contains('cpr') ||
        message.contains('cardiac') ||
        message.contains('heart')) {
      return "For CPR, follow these steps:\n\n1. Check for responsiveness\n2. Call emergency services\n3. Position victim on back\n4. Place hands on center of chest\n5. Compress 2 inches deep at 100-120 per minute\n6. Continue until help arrives\n\nWould you like me to show you the visual guide for CPR?";
    } else if (message.contains('bleeding') ||
        message.contains('cut') ||
        message.contains('wound')) {
      return "For bleeding control:\n\n1. Apply direct pressure with clean cloth\n2. Elevate injured area above heart\n3. Apply pressure for 5+ minutes\n4. Add more dressings if needed\n5. Don't remove original dressing\n6. Seek medical help if bleeding continues\n\nWould you like the visual bleeding control guide?";
    } else if (message.contains('stroke') || message.contains('fast')) {
      return "Use FAST to recognize stroke:\n\nF - Face drooping\nA - Arm weakness\nS - Speech difficulty\nT - Time to call emergency services\n\nIf any signs present, call 911 immediately and note the time symptoms started.";
    } else if (message.contains('asthma') || message.contains('breathing')) {
      return "For asthma attack:\n\n1. Help person sit upright\n2. Use their inhaler if available\n3. Loosen tight clothing\n4. Stay calm and reassuring\n5. If no inhaler or symptoms worsen, call emergency services\n6. Monitor breathing and consciousness";
    } else if (message.contains('choking')) {
      return "For choking:\n\n1. Ask 'Are you choking?'\n2. If they can cough, encourage coughing\n3. If they can't speak or cough:\n   - Stand behind them\n   - Place hands above navel\n   - Give 5 abdominal thrusts\n4. Repeat until object is expelled\n5. Call emergency services if unconscious";
    } else {
      return "I can help with various emergency situations including CPR, bleeding control, stroke recognition, asthma attacks, choking, and more. What specific emergency are you dealing with? You can also ask me to show visual guides for any of these procedures.";
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _startVoiceInput() {
    setState(() {
      _isListening = true;
    });
    _voiceAnimationController.repeat(reverse: true);

    // Simulate voice input
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      setState(() {
        _isListening = false;
        _messageController.text = "What to do for asthma attack?";
      });
      _voiceAnimationController.stop();
      _voiceAnimationController.reset();
    });
  }

  void _showEmergencyGuides() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: _isDarkMode ? AppColors.darkGrey : AppColors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Emergency Guides',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _isDarkMode
                          ? AppColors.lightGrey
                          : AppColors.textDark,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _offlineGuides.length,
                itemBuilder: (context, index) {
                  final guide = _offlineGuides[index];
                  return _buildGuideCard(guide);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuideCard(EmergencyGuide guide) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          guide.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(guide.category),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Steps:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...guide.steps.map((step) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• '),
                          Expanded(child: Text(step)),
                        ],
                      ),
                    )),
                const SizedBox(height: 12),
                const Text(
                  'Visual References:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...guide.visualSteps.map((visual) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.visibility, size: 16),
                          const SizedBox(width: 8),
                          Expanded(child: Text(visual)),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _isDarkMode ? AppThemeV2.dark() : AppThemeV2.light(),
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'First Aid Assistant',
          isDarkMode: _isDarkMode,
          onThemeToggle: _toggleTheme,
        ),
        body: Container(
          decoration: BoxDecoration(
            color: _isDarkMode ? AppColors.darkGrey : AppColors.white,
          ),
          child: Column(
            children: [
              // Emergency Guides Button
              Container(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _showEmergencyGuides,
                    icon: const Icon(Icons.emergency),
                    label: const Text('Emergency Guides (Offline)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryRed,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),

              // Chat Messages
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length + (_isTyping ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _messages.length && _isTyping) {
                      return _buildTypingIndicator();
                    }
                    return _buildMessageBubble(_messages[index]);
                  },
                ),
              ),

              // Input Area
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _isDarkMode ? AppColors.darkGrey : AppColors.white,
                  border: Border(
                    top: BorderSide(
                      color: Colors.grey.shade300,
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    // Voice Input Button
                    AnimatedBuilder(
                      animation: _voiceAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _isListening ? _voiceAnimation.value : 1.0,
                          child: IconButton(
                            onPressed: _isListening ? null : _startVoiceInput,
                            icon: Icon(
                              _isListening ? Icons.mic : Icons.mic_none,
                              color: _isListening
                                  ? AppColors.primaryRed
                                  : Colors.grey,
                            ),
                          ),
                        );
                      },
                    ),

                    // Text Input
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: 'Ask about emergency procedures...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Send Button
                    IconButton(
                      onPressed: _sendMessage,
                      icon: const Icon(Icons.send),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primaryBlue,
              child: const Icon(Icons.medical_services,
                  color: AppColors.white, size: 16),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: message.isUser
                    ? AppColors.primaryBlue
                    : (_isDarkMode ? AppColors.darkGrey : Colors.grey.shade100),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      color: message.isUser
                          ? AppColors.white
                          : (_isDarkMode
                              ? AppColors.lightGrey
                              : AppColors.textDark),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(message.timestamp),
                    style: TextStyle(
                      fontSize: 12,
                      color: message.isUser
                          ? AppColors.white.withValues(alpha: 0.7)
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primaryRed,
              child: const Icon(Icons.person, color: AppColors.white, size: 16),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primaryBlue,
            child: const Icon(Icons.medical_services,
                color: AppColors.white, size: 16),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _isDarkMode ? AppColors.darkGrey : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _isDarkMode ? AppColors.lightGrey : AppColors.textDark,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'AI is typing...',
                  style: TextStyle(
                    color:
                        _isDarkMode ? AppColors.lightGrey : AppColors.textDark,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${timestamp.day}/${timestamp.month}';
    }
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class EmergencyGuide {
  final String title;
  final String category;
  final List<String> steps;
  final List<String> visualSteps;

  EmergencyGuide({
    required this.title,
    required this.category,
    required this.steps,
    required this.visualSteps,
  });
}
