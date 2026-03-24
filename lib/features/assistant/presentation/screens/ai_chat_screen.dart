import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutri_app/core/services/gemini_service.dart';
import 'package:nutri_app/features/meals/presentation/providers/meals_provider.dart';
import 'package:nutri_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:nutri_app/features/dashboard/presentation/screens/dashboard_screen.dart';

// ==========================================
// CHAT MESSAGE MODEL
// ==========================================
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isLoading;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isLoading = false,
  });
}

// ==========================================
// CHAT PROVIDER
// ==========================================
class ChatNotifier extends StateNotifier<List<ChatMessage>> {
  ChatNotifier() : super([
    ChatMessage(
      text: '¡Hola! Soy **NutriBot** 🥦 Tu asistente nutricional con IA.\n\n'
          'Puedo ayudarte con:\n'
          '• 🍳 Recetas saludables\n'
          '• 📊 Análisis de tu día\n'
          '• 💡 Consejos personalizados\n\n'
          'Escribe tu pregunta o usa los botones rápidos de abajo.',
      isUser: false,
      timestamp: DateTime.now(),
    ),
  ]);

  void addMessage(ChatMessage msg) {
    state = [...state, msg];
  }

  void removeLastLoading() {
    state = state.where((m) => !m.isLoading).toList();
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, List<ChatMessage>>((ref) {
  return ChatNotifier();
});


// ==========================================
// CHAT SCREEN
// ==========================================
class AIChatScreen extends ConsumerStatefulWidget {
  const AIChatScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends ConsumerState<AIChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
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

  String _buildUserContext() {
    final computed = ref.read(computedProvider);
    final targets = ref.read(dailyTargetsProvider);
    final user = ref.read(authProvider).user;
    final meals = ref.read(dailyMealsProvider);

    final buf = StringBuffer();
    buf.writeln('Calorías: ${computed.currentCalories}/${targets.targetCalories} kcal');
    buf.writeln('Proteína: ${computed.currentProtein.round()}/${targets.targetProtein.round()}g');
    buf.writeln('Carbs: ${computed.currentCarbs.round()}/${targets.targetCarbs.round()}g');
    buf.writeln('Grasas: ${computed.currentFat.round()}/${targets.targetFat.round()}g');
    buf.writeln('Comidas registradas: ${computed.mealCount}');
    
    if (user != null) {
      buf.writeln('Objetivo: ${user.goal}');
      buf.writeln('Peso: ${user.weight}kg, Altura: ${user.height}cm, Edad: ${user.age}');
      buf.writeln('IMC: ${NutritionCalculator.getIMC(user).toStringAsFixed(1)}');
      if (user.dietaryPreferences.isNotEmpty) {
        buf.writeln('Restricciones: ${user.dietaryPreferences.join(", ")}');
      }
    }

    if (meals.isNotEmpty) {
      buf.writeln('\nComidas de hoy:');
      for (var m in meals) {
        buf.writeln('- ${m.food.name} (${m.quantityGrams.round()}g, ${m.scaledCalories} kcal)');
      }
    }

    return buf.toString();
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty || _isSending) return;
    
    final chatNotifier = ref.read(chatProvider.notifier);
    final gemini = ref.read(geminiServiceProvider);
    
    // Add user message
    chatNotifier.addMessage(ChatMessage(text: text, isUser: true, timestamp: DateTime.now()));
    _controller.clear();
    _scrollToBottom();

    // Add loading indicator
    chatNotifier.addMessage(ChatMessage(text: '...', isUser: false, timestamp: DateTime.now(), isLoading: true));
    _scrollToBottom();

    setState(() => _isSending = true);

    // Get AI response
    final context = _buildUserContext();
    final response = await gemini.sendMessage(text, userContext: context);
    
    // Replace loading with response
    chatNotifier.removeLastLoading();
    chatNotifier.addMessage(ChatMessage(text: response, isUser: false, timestamp: DateTime.now()));
    
    setState(() => _isSending = false);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // --- HEADER ---
            _buildHeader(context, isDark),

            // --- MESSAGES ---
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F7),
                ),
                child: ListView.builder(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    return _buildMessageBubble(context, messages[index], isDark);
                  },
                ),
              ),
            ),

            // --- QUICK ACTIONS ---
            _buildQuickActions(context, isDark),

            // --- INPUT ---
            _buildInputBar(context, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [theme.colorScheme.primary, theme.colorScheme.primary.withOpacity(0.7)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.psychology, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('NutriBot', style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                )),
                Row(
                  children: [
                    Container(
                      width: 8, height: 8,
                      decoration: const BoxDecoration(color: Color(0xFF30D158), shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text('En línea',
                      style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.5)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: theme.colorScheme.onSurface.withOpacity(0.5)),
            onPressed: () {
              ref.read(geminiServiceProvider).resetChat();
              ref.read(chatProvider.notifier).addMessage(ChatMessage(
                text: '🔄 Conversación reiniciada. ¿En qué puedo ayudarte?',
                isUser: false,
                timestamp: DateTime.now(),
              ));
            },
            tooltip: 'Reiniciar chat',
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(BuildContext context, ChatMessage message, bool isDark) {
    final theme = Theme.of(context);
    
    if (message.isLoading) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12, right: 60),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTypingDot(0),
              const SizedBox(width: 4),
              _buildTypingDot(1),
              const SizedBox(width: 4),
              _buildTypingDot(2),
            ],
          ),
        ),
      );
    }

    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          bottom: 12,
          left: message.isUser ? 60 : 0,
          right: message.isUser ? 0 : 60,
        ),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: message.isUser
              ? theme.colorScheme.primary
              : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(message.isUser ? 16 : 4),
            topRight: Radius.circular(message.isUser ? 4 : 16),
            bottomLeft: const Radius.circular(16),
            bottomRight: const Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFormattedText(
              message.text,
              message.isUser ? Colors.white : theme.colorScheme.onSurface,
            ),
            const SizedBox(height: 6),
            Text(
              '${message.timestamp.hour.toString().padLeft(2, '0')}:${message.timestamp.minute.toString().padLeft(2, '0')}',
              style: TextStyle(
                fontSize: 10,
                color: message.isUser
                    ? Colors.white.withOpacity(0.7)
                    : theme.colorScheme.onSurface.withOpacity(0.3),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Simple markdown-like formatter for bold text
  Widget _buildFormattedText(String text, Color baseColor) {
    final spans = <TextSpan>[];
    final regex = RegExp(r'\*\*(.*?)\*\*');
    int lastEnd = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
      }
      spans.add(TextSpan(
        text: match.group(1),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ));
      lastEnd = match.end;
    }
    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }

    return RichText(
      text: TextSpan(
        style: TextStyle(color: baseColor, fontSize: 14, height: 1.5),
        children: spans,
      ),
    );
  }

  Widget _buildTypingDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.3, end: 1.0),
      duration: Duration(milliseconds: 600 + (index * 200)),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(value),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    final actions = [
      {'icon': '🥦', 'label': 'Resumen del día', 'query': 'Dame un resumen y análisis de mi día nutricional'},
      {'icon': '🍳', 'label': 'Receta rápida', 'query': 'Dame una receta rápida alta en proteína y baja en calorías'},
      {'icon': '💡', 'label': 'Consejo', 'query': '¿Qué consejo nutricional me das basado en mi progreso de hoy?'},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: actions.map((a) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ActionChip(
                avatar: Text(a['icon']!, style: const TextStyle(fontSize: 16)),
                label: Text(a['label']!, style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                )),
                backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: theme.colorScheme.primary.withOpacity(0.2)),
                ),
                onPressed: () => _sendMessage(a['query']!),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildInputBar(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.send,
              onSubmitted: _sendMessage,
              decoration: InputDecoration(
                hintText: 'Escribe tu pregunta...',
                hintStyle: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.3)),
                filled: true,
                fillColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF0F0F2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [theme.colorScheme.primary, theme.colorScheme.primary.withOpacity(0.8)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: IconButton(
              onPressed: _isSending ? null : () => _sendMessage(_controller.text),
              icon: Icon(
                _isSending ? Icons.hourglass_top : Icons.send_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
