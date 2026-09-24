import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class Day28LessonView extends StatefulWidget {
  const Day28LessonView({super.key});

  @override
  State<Day28LessonView> createState() => _Day28LessonViewState();
}

class _Day28LessonViewState extends State<Day28LessonView> {
  // 1. We create a WebSocket channel connected to a public echo server.
  // Whatever we send to this server, it instantly sends right back to us!
  final WebSocketChannel _channel = WebSocketChannel.connect(
    Uri.parse('wss://echo.websocket.events'),
  );

  final TextEditingController _controller = TextEditingController();
  final List<String> _messages = [];

  void _sendMessage() {
    if (_controller.text.isNotEmpty) {
      // 2. SEND data to the server via the WebSocket
      _channel.sink.add(_controller.text);
      
      setState(() {
        _messages.insert(0, '📤 You: ${_controller.text}');
      });
      _controller.clear();
    }
  }

  @override
  void dispose() {
    // 3. ALWAYS close the WebSocket connection when the screen is destroyed
    // to prevent memory leaks and zombie connections!
    _channel.sink.close();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 28: WebSockets & Chat'),
        backgroundColor: Colors.pinkAccent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Real-Time WebSockets 🔌',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.pinkAccent),
            ),
            const SizedBox(height: 8),
            const Text(
              'Standard HTTP requests (like REST APIs) are "One-Way": You ask the server for data, and it responds. '
              'You can\'t build a Chat App with that because the server can\'t send you a message until you ask for it!\n\n'
              'WebSockets keep the connection OPEN. The server can push data to your app at any millisecond. '
              'Below is a live connection to an Echo Server. Send a message, and watch it bounce back instantly!',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 24),
            
            // 4. We use a StreamBuilder to LISTEN to the WebSocket stream
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.pinkAccent.shade100, width: 2),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey.shade50,
                ),
                child: StreamBuilder(
                  stream: _channel.stream,
                  builder: (context, snapshot) {
                    // When the server pushes data down the WebSocket, we catch it here!
                    if (snapshot.hasData) {
                      // Note: In a real app, we wouldn't mutate state inside a build method,
                      // but for this simple visual demo, we'll queue it up for the next frame.
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        setState(() {
                          _messages.insert(0, '📥 Server: ${snapshot.data}');
                        });
                      });
                    }

                    return ListView.builder(
                      reverse: true, // Chat apps usually start from the bottom!
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final msg = _messages[index];
                        final isYou = msg.startsWith('📤');
                        return Align(
                          alignment: isYou ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isYou ? Colors.pinkAccent : Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              msg,
                              style: TextStyle(color: isYou ? Colors.white : Colors.black87),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Text Input Row
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Send a message...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed: _sendMessage,
                  backgroundColor: Colors.pinkAccent,
                  child: const Icon(Icons.send, color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
