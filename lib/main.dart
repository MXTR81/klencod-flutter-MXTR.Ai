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

  List> messages = [];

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
                  style: Text
