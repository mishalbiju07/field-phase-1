import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const FieldApp());
}

class FieldApp extends StatelessWidget {
  const FieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF07070B),
        fontFamily: 'Roboto',
      ),
      home: const NetworkScreen(),
    );
  }
}

// ============================================================
// DATA MODELS
// ============================================================

class Device {
  final String name;
  final String id;
  final int rssi;

  Device({
    required this.name,
    required this.id,
    required this.rssi,
  });
}

class Message {
  final String text;
  final DateTime timestamp;
  final bool isSent;
  String status; // 'sending', 'sent', 'delivered', 'seen'

  Message({
    required this.text,
    required this.timestamp,
    required this.isSent,
    this.status = 'sending',
  });
}

// ============================================================
// NETWORK SCREEN - Device Scanner
// ============================================================

class NetworkScreen extends StatefulWidget {
  const NetworkScreen({super.key});

  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> {
  final Random _random = Random();

  Timer? _timer;
  bool _scanning = false;

  List<Device> devices = [
    Device(
      name: 'Nearby peer A',
      id: 'AA:BB:CC:12:34:56',
      rssi: -52,
    ),
    Device(
      name: 'Bridge device',
      id: 'AA:BB:CC:78:90:12',
      rssi: -68,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _scan(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _scan() async {
    if (_scanning) return;

    setState(() {
      _scanning = true;
    });

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      devices = [
        Device(
          name: 'Nearby peer A',
          id: 'AA:BB:CC:12:34:56',
          rssi: -45 - _random.nextInt(25),
        ),
        Device(
          name: 'Bridge device',
          id: 'AA:BB:CC:78:90:12',
          rssi: -55 - _random.nextInt(30),
        ),
        Device(
          name: 'Field device',
          id: 'AA:BB:CC:45:67:89',
          rssi: -65 - _random.nextInt(20),
        ),
      ];

      _scanning = false;
    });
  }

  String signalText(int rssi) {
    if (rssi >= -55) return 'Excellent signal';
    if (rssi >= -70) return 'Good signal';
    if (rssi >= -85) return 'Weak signal';
    return 'Very weak signal';
  }

  IconData signalIcon(int rssi) {
    if (rssi >= -55) return Icons.signal_cellular_4_bar;
    if (rssi >= -70) return Icons.network_cell;
    if (rssi >= -85) return Icons.network_cell;
    return Icons.signal_cellular_0_bar;
  }

  void _openChat(Device device) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(device: device),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07070B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF17141F),
        elevation: 0,
        titleSpacing: 18,
        title: Row(
          children: [
            _buildLogo(),
            const SizedBox(width: 12),
            const Text(
              'Fields',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFFDABEFF),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _scanning ? null : _scan,
            icon: const Icon(
              Icons.refresh_rounded,
              size: 28,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: const Color(0xFFC58AFF),
        backgroundColor: const Color(0xFF17151D),
        onRefresh: () async => _scan(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
          children: [
            _scanCard(),
            const SizedBox(height: 18),
            _statusCard(),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Nearby devices',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${devices.length} found',
                  style: const TextStyle(
                    color: Color(0xFF96919E),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              _scanning
                  ? 'Scanning for nearby BLE devices...'
                  : 'Tap on a device to open chat',
              style: const TextStyle(
                color: Color(0xFF85818C),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 14),
            if (_scanning) _scanningCard(),
            ...devices.map<Widget>(
              (device) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  onTap: () => _openChat(device),
                  child: _deviceCard(device),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    const List<List<int>> pixelMap = [
      [0, 1, 1, 0, 0, 1, 1, 0],
      [1, 1, 1, 1, 1, 1, 1, 1],
      [1, 0, 1, 1, 1, 1, 0, 1],
      [1, 1, 1, 1, 1, 1, 1, 1],
      [0, 1, 1, 1, 1, 1, 1, 0],
      [0, 0, 1, 1, 1, 1, 0, 0],
      [0, 0, 0, 1, 1, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 0],
    ];

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFF1D1B22),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: SizedBox(
          width: 27,
          height: 27,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              8,
              (r) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    8,
                    (c) {
                      final isActive = pixelMap[r][c] == 1;

                      return Container(
                        width: 3,
                        height: 3,
                        margin: const EdgeInsets.all(0.15),
                        decoration: BoxDecoration(
                          color: isActive
                              ? const Color(0xFFDABEFF)
                              : const Color(0xFF1E2130),
                          borderRadius: BorderRadius.circular(0.5),
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFFC099FF)
                                        .withValues(alpha: 0.4),
                                    blurRadius: 2,
                                    spreadRadius: 0.2,
                                  ),
                                ]
                              : null,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _scanCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111017),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFF1C1922),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: const BoxDecoration(
              color: Color(0xFF182830),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Container(
                width: 58,
                height: 58,
                decoration: const BoxDecoration(
                  color: Color(0xFFC58AFF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _scanning
                      ? Icons.bluetooth_searching_rounded
                      : Icons.bluetooth_rounded,
                  color: const Color(0xFF17141F),
                  size: 31,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Discover nearby devices',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Scan for nearby Field devices using Bluetooth Low Energy.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF8E8995),
              height: 1.4,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _scanning ? null : _scan,
              icon: Icon(
                _scanning ? Icons.sync_rounded : Icons.bluetooth_searching_rounded,
              ),
              label: Text(
                _scanning ? 'Scanning...' : 'Scan',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC58AFF),
                foregroundColor: const Color(0xFF17141F),
                disabledBackgroundColor: const Color(0xFF6E587F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusCard() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF111017),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF292330),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              _scanning
                  ? Icons.bluetooth_searching_rounded
                  : Icons.bluetooth_connected_rounded,
              color: const Color(0xFFC58AFF),
              size: 22,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _scanning ? 'Scanning nearby' : 'BLE ready',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _scanning
                      ? 'Searching for devices...'
                      : 'Auto-refresh every 5 seconds',
                  style: const TextStyle(
                    color: Color(0xFF85818C),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (_scanning)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFFC58AFF),
              ),
            ),
        ],
      ),
    );
  }

  Widget _scanningCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF111017),
        borderRadius: BorderRadius.circular(17),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFFC58AFF),
            ),
          ),
          SizedBox(width: 14),
          Text(
            'Looking for nearby BLE devices...',
            style: TextStyle(
              color: Color(0xFFB7B2BC),
            ),
          ),
        ],
      ),
    );
  }

  Widget _deviceCard(Device device) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF111017),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF19171F),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Color(0xFF28222F),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bluetooth_rounded,
              color: Color(0xFFC58AFF),
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  device.id,
                  style: const TextStyle(
                    color: Color(0xFF77727D),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  signalText(device.rssi),
                  style: const TextStyle(
                    color: Color(0xFF908A97),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Icon(
                signalIcon(device.rssi),
                size: 22,
                color: const Color(0xFFC58AFF),
              ),
              const SizedBox(height: 4),
              Text(
                '${device.rssi} dBm',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'BLE',
                style: TextStyle(
                  color: Color(0xFF77727D),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// CHAT SCREEN - Message with Device
// ============================================================

class ChatScreen extends StatefulWidget {
  final Device device;

  const ChatScreen({
    super.key,
    required this.device,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Message> messages = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Add initial welcome message
    messages.add(
      Message(
        text: 'Connected to ${widget.device.name}',
        timestamp: DateTime.now(),
        isSent: false,
        status: 'seen',
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final message = Message(
      text: _messageController.text,
      timestamp: DateTime.now(),
      isSent: true,
      status: 'sending',
    );

    setState(() {
      messages.add(message);
    });

    _messageController.clear();

    // Scroll to bottom
    Future.delayed(const Duration(milliseconds: 100), () {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });

    // Change to sent after 0.5s
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          message.status = 'sent';
        });
      }
    });

    // Change to delivered after 1.5s
    Future.delayed(const Duration(seconds: 1, milliseconds: 500), () {
      if (mounted) {
        setState(() {
          message.status = 'delivered';
        });
      }
    });

    // Change to seen after 2.5s
    Future.delayed(const Duration(seconds: 2, milliseconds: 500), () {
      if (mounted) {
        setState(() {
          message.status = 'seen';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07070B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF17141F),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.device.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              widget.device.id,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF96919E),
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF28222F),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.signal_cellular_4_bar,
                  size: 16,
                  color: Color(0xFFC58AFF),
                ),
                const SizedBox(width: 6),
                Text(
                  '${widget.device.rssi} dBm',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages List
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 64,
                          color: const Color(0xFF96919E),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No messages yet',
                          style: TextStyle(
                            color: Color(0xFF96919E),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      return _buildMessageBubble(message);
                    },
                  ),
          ),
          // Message Input
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Message message) {
    String tickStatus = '';
    if (message.isSent) {
      if (message.status == 'seen') {
        tickStatus = '✓✓';
      } else if (message.status == 'delivered') {
        tickStatus = '✓✓';
      } else if (message.status == 'sent') {
        tickStatus = '✓';
      } else {
        tickStatus = '◯'; // Sending
      }
    }

    return Align(
      alignment: message.isSent ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: message.isSent
                ? const Color(0xFFC58AFF)
                : const Color(0xFF1F1D26),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: TextStyle(
                  fontSize: 15,
                  color: message.isSent
                      ? const Color(0xFF17141F)
                      : const Color(0xFFE5E1EB),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    DateFormat('HH:mm').format(message.timestamp),
                    style: TextStyle(
                      fontSize: 11,
                      color: message.isSent
                          ? const Color(0xFF17141F).withValues(alpha: 0.6)
                          : const Color(0xFF96919E),
                    ),
                  ),
                  if (message.isSent) ...[
                    const SizedBox(width: 4),
                    Text(
                      tickStatus,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: message.status == 'seen'
                            ? const Color(0xFF17141F)
                            : const Color(0xFF17141F).withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF111017),
        border: Border(
          top: BorderSide(
            color: Color(0xFF1C1922),
          ),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.white,
                ),
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: const TextStyle(
                    color: Color(0xFF77727D),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(
                      color: Color(0xFF1C1922),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(
                      color: Color(0xFFC58AFF),
                      width: 2,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                maxLines: null,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFC58AFF),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: _sendMessage,
                icon: const Icon(
                  Icons.send_rounded,
                  color: Color(0xFF17141F),
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
