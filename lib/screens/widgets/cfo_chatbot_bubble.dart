import 'package:flutter/material.dart';
import 'package:rupee_forge/services/api_service.dart';

class CfoChatbotBubble extends StatefulWidget {
  const CfoChatbotBubble({super.key});

  @override
  State<CfoChatbotBubble> createState() => _CfoChatbotBubbleState();
}

class _CfoChatbotBubbleState extends State<CfoChatbotBubble> {
  bool _isExpanded = false;
  final TextEditingController _chatController = TextEditingController();
  final List<String> _messages = [];

  void _sendMessage() {
     if (_chatController.text.isEmpty) return;
     
     setState(() {
       _messages.insert(0, "User: ${_chatController.text}");
     });

     final userQuery = _chatController.text;
     _chatController.clear();

     // Execute Live Gemini API Request via the Python Backend
     Future.microtask(() async {
        final reply = await ApiService().chatWithAI(userQuery);
        if (!mounted) return;

        setState(() {
           _messages.insert(0, "CA-CFO: $reply");
        });
     });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isExpanded) {
        return FloatingActionButton.extended(
            onPressed: () => setState(() => _isExpanded = true), 
            icon: const Icon(Icons.auto_awesome),
            label: const Text("Ask CA-CFO"),
            backgroundColor: Colors.purpleAccent.shade400,
            foregroundColor: Colors.white,
        );
    }

    return Material(
       elevation: 8,
       borderRadius: BorderRadius.circular(16),
       child: Container(
         width: MediaQuery.of(context).size.width * 0.85,
         height: 350,
         decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.purpleAccent.shade700)
         ),
         child: Column(
            children: [
               _buildChatHeader(),
               Expanded(
                 child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    reverse: true, // Last message at bottom
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                       final msg = _messages[index];
                       final isBot = msg.startsWith("CA-CFO:");
                       return Align(
                          alignment: isBot ? Alignment.centerLeft : Alignment.centerRight,
                          child: Container(
                             margin: const EdgeInsets.symmetric(vertical: 4),
                             padding: const EdgeInsets.all(12),
                             decoration: BoxDecoration(
                                color: isBot ? Colors.grey.shade900 : Colors.purple.shade900,
                                borderRadius: BorderRadius.circular(12)
                             ),
                             child: Text(msg.replaceAll("CA-CFO: ", "").replaceAll("User: ", ""), style: const TextStyle(fontSize: 14)),
                          )
                       );
                    }
                 )
               ),
               _buildChatInput()
            ],
         ),
       )
    );
  }

  Widget _buildChatHeader() {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
           color: Colors.purple.shade900,
           borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16))
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text("Gemini CA-CFO", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
            IconButton(
               icon: const Icon(Icons.close, color: Colors.white, size: 20),
               padding: EdgeInsets.zero,
               constraints: const BoxConstraints(),
               onPressed: () => setState(() => _isExpanded = false),
            )
          ],
        )
      );
  }

  Widget _buildChatInput() {
     return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
           children: [
              Expanded(
                 child: TextField(
                    controller: _chatController,
                    decoration: const InputDecoration(
                       hintText: "Ask about loans, tax, or trends...",
                       filled: true,
                       fillColor: Colors.black26,
                       border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(20)), borderSide: BorderSide.none),
                       contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8)
                    ),
                    onSubmitted: (val) => _sendMessage(),
                 )
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                 backgroundColor: Colors.purpleAccent,
                 child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 18),
                    onPressed: _sendMessage,
                 )
              )
           ],
        ),
     );
  }
}
