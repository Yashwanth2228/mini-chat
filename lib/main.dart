import 'package:flutter/material.dart';

void main() {
  runApp(const MiniChatApp());
}

// Main application
class MiniChatApp extends StatefulWidget {
  const MiniChatApp({super.key});

  @override
  State<MiniChatApp> createState() => _MiniChatAppState();
}

class _MiniChatAppState extends State<MiniChatApp> {
  ThemeMode themeMode = ThemeMode.light;

  void toggleTheme() {
    setState(() {
      themeMode = themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mini Chat',

      // Light theme
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1976D2),
          foregroundColor: Colors.white,
        ),
        useMaterial3: true,
      ),

      // Dark theme
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E1E1E),
          foregroundColor: Colors.white,
        ),
        useMaterial3: true,
      ),

      themeMode: themeMode,

      home: ChatScreen(
        onThemeToggle: toggleTheme,
        isDarkMode: themeMode == ThemeMode.dark,
      ),
    );
  }
}

// Message data model
class ChatMessage {
  String sender;
  String english;
  String telugu;
  DateTime time;
  bool showTelugu;

  ChatMessage({
    required this.sender,
    required this.english,
    required this.telugu,
    required this.time,
    this.showTelugu = false,
  });
}

// Main chat screen
class ChatScreen extends StatefulWidget {
  final VoidCallback onThemeToggle;
  final bool isDarkMode;

  const ChatScreen({
    super.key,
    required this.onThemeToggle,
    required this.isDarkMode,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController messageController =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  // Initial five messages
  final List<ChatMessage> messages = [
    ChatMessage(
      sender: 'Ravi',
      english: 'Good morning!',
      telugu: 'శుభోదయం!',
      time: DateTime.now(),
    ),
    ChatMessage(
      sender: 'Me',
      english: 'How are you?',
      telugu: 'మీరు ఎలా ఉన్నారు?',
      time: DateTime.now(),
    ),
    ChatMessage(
      sender: 'Ravi',
      english: 'I am fine, thank you.',
      telugu: 'నేను బాగున్నాను, ధన్యవాదాలు.',
      time: DateTime.now(),
    ),
    ChatMessage(
      sender: 'Ravi',
      english: 'Are you coming to the meeting?',
      telugu: 'మీరు సమావేశానికి వస్తున్నారా?',
      time: DateTime.now(),
    ),
    ChatMessage(
      sender: 'Me',
      english: 'Yes, I will be there at 10.',
      telugu: 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.',
      time: DateTime.now(),
    ),
  ];

  // Send a new message
  void sendMessage() {
    String text = messageController.text.trim();

    if (text.isEmpty) {
      return;
    }

    setState(() {
      messages.add(
        ChatMessage(
          sender: 'Me',
          english: text,
          telugu: text,
          time: DateTime.now(),
        ),
      );
    });

    messageController.clear();

    // Scroll to newest message
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Switch between English and Telugu
  void translateMessage(ChatMessage message) {
    setState(() {
      message.showTelugu = !message.showTelugu;
    });
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mini Chat',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        // Theme toggle button
        actions: [
          IconButton(
            onPressed: widget.onThemeToggle,
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            tooltip: widget.isDarkMode
                ? 'Switch to Light Mode'
                : 'Switch to Dark Mode',
          ),
        ],
      ),

      body: Column(
        children: [
          // Display messages
          Expanded(
            child: MessageList(
              messages: messages,
              scrollController: scrollController,
              onTranslate: translateMessage,
              isDarkMode: widget.isDarkMode,
            ),
          ),

          // Message input area
          MessageInput(
            controller: messageController,
            onSend: sendMessage,
          ),
        ],
      ),
    );
  }
}

// Widget to display the message list
class MessageList extends StatelessWidget {
  final List<ChatMessage> messages;
  final ScrollController scrollController;
  final Function(ChatMessage) onTranslate;
  final bool isDarkMode;

  const MessageList({
    super.key,
    required this.messages,
    required this.scrollController,
    required this.onTranslate,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.all(12),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        return ChatBubble(
          message: messages[index],
          onTranslate: () => onTranslate(messages[index]),
          isDarkMode: isDarkMode,
        );
      },
    );
  }
}

// Individual chat bubble
class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback onTranslate;
  final bool isDarkMode;

  const ChatBubble({
    super.key,
    required this.message,
    required this.onTranslate,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    bool isMe = message.sender == 'Me';

    String displayText = message.showTelugu
        ? message.telugu
        : message.english;

    String formattedTime =
        '${message.time.hour.toString().padLeft(2, '0')}:'
        '${message.time.minute.toString().padLeft(2, '0')}';

    return Align(
      alignment:
          isMe ? Alignment.centerRight : Alignment.centerLeft,

      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),

        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),

        decoration: BoxDecoration(
          color: isMe
              ? (isDarkMode
                  ? const Color(0xFF174A83)
                  : const Color(0xFFD7EAFE))
              : (isDarkMode
                  ? const Color(0xFF303030)
                  : Colors.white),

          borderRadius: BorderRadius.circular(14),

          border: Border.all(
            color: isDarkMode
                ? Colors.white10
                : Colors.black12,
          ),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sender name
            Text(
              message.sender,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDarkMode
                    ? Colors.lightBlueAccent
                    : Colors.blue,
              ),
            ),

            const SizedBox(height: 5),

            // Message text
            Text(
              displayText,
              style: TextStyle(
                fontSize: 16,
                color: isDarkMode
                    ? Colors.white
                    : Colors.black87,
              ),
            ),

            const SizedBox(height: 6),

            // Time and translate button
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  formattedTime,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDarkMode
                        ? Colors.white60
                        : Colors.grey,
                  ),
                ),

                const SizedBox(width: 12),

                TextButton(
                  onPressed: onTranslate,
                  child: Text(
                    message.showTelugu
                        ? 'English'
                        : 'Translate',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Widget for typing and sending messages
class MessageInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const MessageInput({
    super.key,
    required this.controller,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    bool isDarkMode =
        Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(10),

      decoration: BoxDecoration(
        color: isDarkMode
            ? const Color(0xFF1E1E1E)
            : Colors.white,

        border: Border(
          top: BorderSide(
            color: isDarkMode
                ? Colors.white12
                : Colors.black12,
          ),
        ),
      ),

      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onSubmitted: (_) => onSend(),

              style: TextStyle(
                color: isDarkMode
                    ? Colors.white
                    : Colors.black,
              ),

              decoration: InputDecoration(
                hintText: 'Type a message...',

                hintStyle: TextStyle(
                  color: isDarkMode
                      ? Colors.white60
                      : Colors.grey,
                ),

                filled: true,

                fillColor: isDarkMode
                    ? const Color(0xFF303030)
                    : Colors.grey.shade100,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                ),

                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          IconButton(
            onPressed: onSend,
            icon: const Icon(Icons.send),
            color: Colors.blue,
            iconSize: 30,
          ),
        ],
      ),
    );
  }
}
