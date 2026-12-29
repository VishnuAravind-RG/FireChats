import 'history_search.dart';
import 'dart:async';
import 'message_delivery.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'dart:convert';

class ChatScreen extends StatefulWidget {
  final String userName;
  final String userId;
  final String profilePic;

  const ChatScreen({
    super.key,
    required this.userName,
    required this.userId,
    required this.profilePic,
  });

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final MessageDelivery _delivery = MessageDelivery();
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _events;
  late final String? currentUserId;
  late final String _chatId;
  late final CollectionReference<Map<String, dynamic>> _messages;
  late Stream<QuerySnapshot<Map<String, dynamic>>> _history;
  String? _error;
  bool _searching = false;
  final _query = ValueNotifier<String>('');
  QuerySnapshot<Map<String, dynamic>>? _indexed;
  late HistorySearch _index;

  void _toggleSearch() {
    setState(() => _searching = !_searching);
    _query.value = '';
  }

  bool _relayDown = false;
  static const _relay = String.fromEnvironment('FIRECHATS_RELAY');

  @override
  void initState() {
    super.initState();
    currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) return;
    _chatId = ([currentUserId!, widget.userId]..sort()).join('_');
    _messages = FirebaseFirestore.instance.collection('chats')
        .doc(_chatId).collection('messages');
    _listen();
    if (_relay.isNotEmpty) _connectWebSocket();
  }

  void _listen() {
    _history = _messages.orderBy('timestamp').snapshots();
  }

  void _connectWebSocket() {
    _events?.cancel();
    _channel?.sink.close();
    _channel = null;
    _relayDown = false;
    try {
      final endpoint = Uri.parse('$_relay/ws/${Uri.encodeComponent(currentUserId!)}');
      if (endpoint.scheme != 'wss' || endpoint.host.isEmpty) {
        throw const FormatException('Expected a secure relay');
      }
      final channel = WebSocketChannel.connect(endpoint);
      _channel = channel;
      void disconnected() {
        if (mounted && identical(_channel, channel)) {
          setState(() => _relayDown = true);
        }
      }
      // Both clients already subscribe to Firestore. Echoes are never writes.
      _events = channel.stream.listen((_) {},
          onError: (Object _) => disconnected(), onDone: disconnected,
          cancelOnError: true);
      channel.ready.catchError((Object _) => disconnected());
    } catch (_) {
      _relayDown = true;
    }
  }

  Future<void> _sendMessage() async {
    final draft = _messageController.text;
    if (draft.trim().isEmpty || _delivery.busy) return;
    if (FirebaseAuth.instance.currentUser?.uid != currentUserId) {
      setState(() => _error = 'Your session changed. Reopen the conversation.');
      return;
    }
    setState(() => _error = null);
    try {
      final sent = await _delivery.send(
        draft: draft,
        create: (text) => {
          'messageId': _messages.doc().id,
          'chatId': _chatId,
          'senderId': currentUserId,
          'receiverId': widget.userId,
          'message': text,
          'timestamp': Timestamp.now(),
          'seen': false,
        },
        persist: (message) => _messages.doc(message['messageId'] as String).set(message),
        notify: (message) {
          if (!mounted || _relayDown || _channel == null) return;
          try {
            _channel!.sink.add(jsonEncode({
              ...message,
              'timestamp': (message['timestamp'] as Timestamp).millisecondsSinceEpoch,
            }));
          } catch (_) {
            setState(() => _relayDown = true);
          }
        },
      );
      if (!mounted || !sent) return;
      if (_messageController.text == draft) _messageController.clear();
      if (!_searching) _scrollToBottom();
    } catch (_) {
      if (mounted) {
        _error = 'Send unconfirmed. Send the unchanged draft again to retry.';
      }
    } finally {
      if (mounted) setState(() {});
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (currentUserId == null) {
      return Scaffold(appBar: AppBar(title: const Text('Chat')),
          body: const Center(child: Text('Sign in to open this conversation.')));
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54),
        actions: [
          IconButton(
            tooltip: _searching ? 'Close search' : 'Search conversation',
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: _toggleSearch,
          ),
        ],
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: widget.profilePic.isNotEmpty
                  ? NetworkImage(widget.profilePic)
                  : const AssetImage("assets/background.png")
                      as ImageProvider, // ✅ Default image fallback
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(widget.userName, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_searching)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(labelText: 'Find in conversation'),
                onChanged: (value) => _query.value = value,
              ),
            ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _history,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: TextButton(
                    onPressed: () => setState(_listen),
                    child: const Text('Could not load messages. Retry'),
                  ));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No messages yet."));
                }

                final data = snapshot.data!;
                final messages = data.docs;
                if (!identical(data, _indexed)) {
                  _index = HistorySearch(messages.map((doc) => doc.data()['message']));
                  _indexed = data;
                }
                return ValueListenableBuilder<String>(
                  valueListenable: _query,
                  builder: (context, query, _) {
                    final filtering = query.trim().isNotEmpty;
                    final hits = filtering ? _index.matches(query) : null;
                    if (hits != null && hits.isEmpty) {
                      return Center(child: TextButton(
                        onPressed: _toggleSearch,
                        child: const Text('No matches. Show all messages'),
                      ));
                    }
                    return Column(children: [
                      if (hits != null)
                        Semantics(liveRegion: true, child: Text('${hits.length} matches')),
                      Expanded(child: ListView.builder(
                        key: ValueKey(query),
                        controller: _scrollController,
                        itemCount: hits?.length ?? messages.length,
                        itemBuilder: (context, index) {
                          final row = messages[hits?[index] ?? index].data();
                          final raw = row['timestamp'];
                          final time = raw is Timestamp
                              ? raw.toDate()
                              : legacyMessageTime(raw);
                          final text = row['message'];
                          return _buildMessageBubble(
                            text is String ? text : 'Unsupported message',
                            row['senderId'] == currentUserId,
                            row['seen'] == true,
                            time,
                          );
                        },
                      )),
                    ]);
                  },
                );
              },
            ),
          ),
          if (_relayDown)
            TextButton(
              onPressed: () => setState(_connectWebSocket),
              child: const Text('Relay offline. Firestore still active. Retry relay'),
            ),
          if (_error != null)
            Semantics(liveRegion: true, child: Text(_error!)),
          if (_delivery.busy)
            const LinearProgressIndicator(semanticsLabel: 'Waiting for confirmation'),
          SafeArea(top: false, child: _buildMessageComposer()),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(
      String message, bool isMe, bool seen, DateTime? timestamp) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isMe ? const Color(0xFFDCF8C6) : Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text(message, style: const TextStyle(fontSize: 16)),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        timestamp == null ? 'Time unavailable' : "${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}",
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      if (isMe) const SizedBox(width: 5),
                      if (isMe)
                        Icon(Icons.done_all,
                            size: 18, color: seen ? Colors.blue : Colors.grey),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageComposer() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
              decoration: const InputDecoration(
                  hintText: "Type a message", border: InputBorder.none),
            ),
          ),
          IconButton(
              icon: const Icon(Icons.send, color: Color(0xFF075E54)),
              tooltip: _delivery.busy ? 'Sending' : 'Send message',
              onPressed: _delivery.busy ? null : _sendMessage),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _query.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    _events?.cancel();
    _channel?.sink.close();
    super.dispose();
  }
}
