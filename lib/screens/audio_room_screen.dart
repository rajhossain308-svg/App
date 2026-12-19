import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/room_model.dart';
import '../widgets/chat_panel.dart';
import '../widgets/seat_widget.dart';

class AudioRoomScreen extends StatefulWidget {
  const AudioRoomScreen({
    super.key,
    required this.room,
    required this.userName,
  });

  final RoomModel room;
  final String userName;

  @override
  State<AudioRoomScreen> createState() => _AudioRoomScreenState();
}

class _AudioRoomScreenState extends State<AudioRoomScreen> {
  static const String _myId = 'me';
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Random _random = Random();

  Timer? _roomTimer;
  Timer? _speakerSimTimer;
  int _elapsedSeconds = 0;
  String? _floatingEmoji;
  Timer? _emojiTimer;

  RoomModel get room => widget.room;

  SeatModel? get _mySeat {
    for (final s in room.seats) {
      if (s.userId == _myId) return s;
    }
    return null;
  }

  bool get _amIHost => _mySeat?.isHost ?? false;

  @override
  void initState() {
    super.initState();
    _roomTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsedSeconds++);
    });

    _speakerSimTimer = Timer.periodic(const Duration(milliseconds: 1800), (_) {
      if (!mounted) return;
      bool changed = false;
      for (final s in room.seats) {
        if (s.isOccupied && s.userId != _myId && !s.isMuted) {
          final next = _random.nextBool();
          if (next != s.isSpeaking) {
            s.isSpeaking = next;
            changed = true;
          }
        }
      }
      if (changed) setState(() {});
    });
  }

  @override
  void dispose() {
    _roomTimer?.cancel();
    _speakerSimTimer?.cancel();
    _emojiTimer?.cancel();
    _chatController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _formatTimer(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _timeNow() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontSize: 12)),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _addSystemMsg(String text) {
    setState(() {
      room.messages.add(
        ChatMessage(
          id: 'sys-${DateTime.now().microsecondsSinceEpoch}',
          text: text,
          time: _timeNow(),
          isSystem: true,
        ),
      );
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _onSeatTap(SeatModel seat) {
    if (!seat.isOccupied) {
      final previous = _mySeat;
      final wasHost = previous?.isHost ?? false;
      setState(() {
        previous?.clear();
        seat.userId = _myId;
        seat.name = widget.userName;
        seat.isHost = wasHost;
        seat.isMuted = true;
        seat.isSpeaking = false;
        seat.color = const Color(0xFF10B981);
        room.handRaised = false;
      });
      _addSystemMsg('${widget.userName} স্পিকার সিট ${seat.seatNo}-এ যোগ দিয়েছেন।');
      return;
    }

    final isMe = seat.userId == _myId;
    if (!isMe && !_amIHost) {
      _toast('${seat.name ?? 'স্পিকার'} (সিট ${seat.seatNo})');
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF18181B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              seat.name ?? 'স্পিকার',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              seat.isHost ? '👑 রুম হোস্ট' : '🎤 স্পিকার (সিট ${seat.seatNo})',
              style: const TextStyle(fontSize: 12, color: Color(0xFFA1A1AA)),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  setState(() {
                    seat.isMuted = !seat.isMuted;
                    seat.isSpeaking = !seat.isMuted;
                  });
                  _toast(seat.isMuted ? 'মিউট করা হয়েছে' : 'আনমিউট করা হয়েছে');
                },
                icon: Icon(
                  seat.isMuted ? Icons.mic_rounded : Icons.mic_off_rounded,
                ),
                label: Text(
                  seat.isMuted ? 'মাইক আনমিউট করুন' : 'মাইক মিউট করুন',
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFB7185),
                  side: const BorderSide(color: Color(0xFF881337)),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  final removedName = seat.name ?? 'স্পিকার';
                  setState(() => seat.clear());
                  _addSystemMsg(
                    isMe
                        ? '${widget.userName} সিট থেকে নিচে নেমেছেন।'
                        : '$removedName-কে সিট থেকে নামানো হয়েছে।',
                  );
                },
                icon: const Icon(Icons.arrow_downward_rounded),
                label: Text(
                  isMe ? 'সিট থেকে নিচে নামুন' : 'সিট থেকে নামিয়ে দিন',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleMic() {
    final mySeat = _mySeat;
    if (mySeat == null) {
      _toast('আগে যেকোনো একটি খালি সিটে (+) বসুন!');
      return;
    }
    setState(() {
      mySeat.isMuted = !mySeat.isMuted;
      mySeat.isSpeaking = !mySeat.isMuted;
    });
    _toast(mySeat.isMuted ? 'মাইক মিউট করা হয়েছে' : 'মাইক অন—এখন কথা বলুন');
  }

  void _toggleRaiseHand() {
    if (_mySeat != null) {
      _toast('আপনি ইতিমধ্যেই স্পিকার সিটে আছেন!');
      return;
    }
    setState(() => room.handRaised = !room.handRaised);
    if (room.handRaised) {
      _addSystemMsg('${widget.userName} কথা বলার জন্য হাত তুলেছেন ✋');
    }
  }

  void _sendMessage() {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;
    final mySeat = _mySeat;
    final role = mySeat != null
        ? (mySeat.isHost ? 'হোস্ট' : 'স্পিকার')
        : 'শ্রোতা';
    setState(() {
      room.messages.add(
        ChatMessage(
          id: 'msg-${DateTime.now().microsecondsSinceEpoch}',
          author: widget.userName,
          role: role,
          text: text,
          time: _timeNow(),
        ),
      );
      _chatController.clear();
    });
    _scrollToBottom();
  }

  void _triggerEmoji(String emoji) {
    _emojiTimer?.cancel();
    setState(() => _floatingEmoji = emoji);
    _emojiTimer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _floatingEmoji = null);
    });
  }

  void _leaveRoom() {
    _mySeat?.clear();
    room.handRaised = false;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final mySeat = _mySeat;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          _mySeat?.clear();
          room.handRaised = false;
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF09090B),
        appBar: AppBar(
          backgroundColor: const Color(0xFF09090B),
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            onPressed: _leaveRoom,
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 28),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      room.topic,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF6EE7B7),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatTimer(_elapsedSeconds),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFFA1A1AA),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                room.title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          actions: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF18181B),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFF27272A)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.people_outline_rounded,
                    size: 14,
                    color: Color(0xFF34D399),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${room.listeners}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {
                Clipboard.setData(
                  ClipboardData(
                    text: 'আড্ডা রুম: ${room.title} (${room.topic})',
                  ),
                );
                _toast('রুমের তথ্য কপি হয়েছে!');
              },
              icon: const Icon(Icons.share_outlined, size: 20),
            ),
          ],
        ),
        body: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF18181B).withOpacity(0.85),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFF27272A)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'স্পিকার স্টেজ (৮টি সিট)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF27272A),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                mySeat != null
                                    ? (mySeat.isHost
                                        ? '👑 হোস্ট'
                                        : '🎤 সিট ${mySeat.seatNo}')
                                    : '🎧 শ্রোতা',
                                style: const TextStyle(fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: room.seats.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 8,
                            childAspectRatio: 0.85,
                          ),
                          itemBuilder: (context, idx) {
                            final seat = room.seats[idx];
                            return SeatWidget(
                              seat: seat,
                              isMe: seat.userId == _myId,
                              onTap: () => _onSeatTap(seat),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'রিঅ্যাকশন:',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFFA1A1AA),
                        ),
                      ),
                      Row(
                        children: ['👏', '❤️', '😂', '🔥', '🎤'].map((emoji) {
                          return Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: InkWell(
                              onTap: () => _triggerEmoji(emoji),
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF18181B),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF27272A),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  emoji,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ChatPanel(
                      messages: room.messages,
                      controller: _chatController,
                      scrollController: _scrollController,
                      onSend: _sendMessage,
                      handRaised: room.handRaised,
                    ),
                  ),
                ],
              ),
            ),
            if (_floatingEmoji != null)
              Positioned(
                bottom: 90,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Center(
                    child: Text(
                      _floatingEmoji!,
                      style: const TextStyle(fontSize: 54),
                    ),
                  ),
                ),
              ),
          ],
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
          decoration: const BoxDecoration(
            color: Color(0xFF09090B),
            border: Border(top: BorderSide(color: Color(0xFF27272A))),
          ),
          child: Row(
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFB7185),
                  side: const BorderSide(color: Color(0xFF881337)),
                ),
                onPressed: _leaveRoom,
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text('বের হন'),
              ),
              const Spacer(),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: room.handRaised
                      ? const Color(0xFFFCD34D)
                      : const Color(0xFFE4E4E7),
                  side: BorderSide(
                    color: room.handRaised
                        ? const Color(0xFFF59E0B)
                        : const Color(0xFF3F3F46),
                  ),
                ),
                onPressed: _toggleRaiseHand,
                child: Text(room.handRaised ? '✋ তোলা আছে' : '✋ হাত তুলুন'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: mySeat == null
                      ? const Color(0xFF27272A)
                      : mySeat.isMuted
                          ? const Color(0xFF3F3F46)
                          : const Color(0xFF10B981),
                  foregroundColor: mySeat != null && !mySeat.isMuted
                      ? const Color(0xFF09090B)
                      : const Color(0xFFF4F4F5),
                ),
                onPressed: _toggleMic,
                icon: Icon(
                  mySeat != null && !mySeat.isMuted
                      ? Icons.mic_rounded
                      : Icons.mic_off_rounded,
                  size: 18,
                ),
                label: Text(
                  mySeat == null
                      ? 'মাইক বন্ধ'
                      : mySeat.isMuted
                          ? 'মিউট'
                          : 'মাইক অন',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
