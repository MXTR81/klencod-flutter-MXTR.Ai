
import 'package:flutter/material.dart';
import 'brain.dart';
import 'memory.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NXTRApp());
}

class NXTRApp extends StatelessWidget {
  const NXTRApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NXTR AQL',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF09090F),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF9B5CFF),
          secondary: Color(0xFFB78AFF),
        ),
      ),
      home: const ChatScreen(),
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final NXTRBrain brain = NXTRBrain();
  final NXTRMemory memory = NXTRMemory();

  List<Map<String, dynamic>> messages = [];

  bool loading = false;

  @override
  void initState() {
    super.initState();
    loadMessages();
  }

  Future<void> loadMessages() async {
    final saved = await memory.load();

    if (!mounted) return;

    setState(() {
      messages = saved;
    });

    scrollToBottom();
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scrollController.hasClients) return;

      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> sendMessage() async {
    final text = controller.text.trim();

    if (text.isEmpty || loading) return;

    controller.clear();

    setState(() {
      messages.add({
        'role': 'user',
        'content': text,
      });

      loading = true;
    });

    scrollToBottom();

    try {
      final reply = await brain.respond(text);

      if (!mounted) return;

      setState(() {
        messages.add({
          'role': 'assistant',
          'content': reply,
        });
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        messages.add({
          'role': 'assistant',
          'content': 'تعذر الاتصال بعَقل. تحقق من إعدادات الاتصال بالخادم.',
        });
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
        scrollToBottom();
      }
    }
  }

  Future<void> newChat() async {
    await memory.clear();

    if (!mounted) return;

    setState(() {
      messages.clear();
      loading = false;
    });
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              buildHeader(),

              Expanded(
                child: messages.isEmpty
                    ? buildWelcome()
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.all(18),
                        itemCount: messages.length + (loading ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == messages.length) {
                            return buildTyping();
                          }

                          return buildMessage(messages[index]);
                        },
                      ),
              ),

              buildInput(),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 15,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF101019),
        border: Border(
          bottom: BorderSide(
            color: Color(0xFF292238),
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF7C35D9),
                  Color(0xFFBB83FF),
                ],
              ),
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 25,
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NXTR AQL',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'عَقل • مساعدك الذكي',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFFB78AFF),
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: loading ? null : newChat,
            icon: const Icon(
              Icons.add_comment_outlined,
              color: Color(0xFFB78AFF),
            ),
            tooltip: 'محادثة جديدة',
          ),
        ],
      ),
    );
  }

  Widget buildWelcome() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 85,
              height: 85,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF211435),
                border: Border.all(
                  color: const Color(0xFF9955E8),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF9B5CFF)
                        .withOpacity(0.2),
                    blurRadius: 35,
                  ),
                ],
              ),
              child: const Icon(
                Icons.psychology_alt,
                size: 45,
                color: Color(0xFFBD91FF),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'أهلاً بك في عَقل',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'أنا NXTR AQL، كيف يمكنني مساعدتك اليوم؟',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white54,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildMessage(Map<String, dynamic> message) {
    final isUser = message['role'] == 'user';

    return Align(
      alignment:
          isUser ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isUser
              ? const Color(0xFF38205B)
              : const Color(0xFF171721),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: isUser
                ? const Color(0xFF8750C8)
                : const Color(0xFF302A3D),
          ),
        ),
        child: Text(
          message['content']?.toString() ?? '',
          style: const TextStyle(
            fontSize: 14,
            height: 1.7,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget buildTyping() {
    return const Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: EdgeInsets.all(15),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFFB78AFF),
              ),
            ),
            SizedBox(width: 12),
            Text(
              'عَقل يفكر...',
              style: TextStyle(
                color: Color(0xFFB78AFF),
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildInput() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: Color(0xFF101019),
        border: Border(
          top: BorderSide(
            color: Color(0xFF292238),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 5,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => sendMessage(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'اكتب رسالتك إلى عَقل...',
                hintStyle: const TextStyle(
                  color: Colors.white38,
                ),
                filled: true,
                fillColor: const Color(0xFF1B1B26),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Color(0xFF853BDA),
                  Color(0xFFB77CFF),
                ],
              ),
            ),
            child: IconButton(
              onPressed: loading ? null : sendMessage,
              icon: const Icon(
                Icons.arrow_upward,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
