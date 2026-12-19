import 'package:flutter/material.dart';
import '../data/mock_rooms.dart';
import '../models/room_model.dart';
import 'audio_room_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<RoomModel> _rooms = createInitialRooms();
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'সব';
  String _userName = 'আপনি';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<RoomModel> get _filteredRooms {
    final q = _searchController.text.trim().toLowerCase();
    return _rooms.where((r) {
      final matchCat =
          _selectedCategory == 'সব' || r.topic == _selectedCategory;
      final matchQ = q.isEmpty ||
          r.title.toLowerCase().contains(q) ||
          r.hostName.toLowerCase().contains(q) ||
          r.topic.toLowerCase().contains(q);
      return matchCat && matchQ;
    }).toList();
  }

  void _openRoom(RoomModel room) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => AudioRoomScreen(room: room, userName: _userName),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _showCreateRoomModal() {
    final titleCtrl = TextEditingController();
    String topic = 'আড্ডা';
    String visibility = 'পাবলিক';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF18181B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'নতুন অডিও রুম খুলুন',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: 'রুমের নাম',
                  hintText: 'যেমন: রাতের আড্ডা ও গান',
                  filled: true,
                  fillColor: const Color(0xFF09090B),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: topic,
                dropdownColor: const Color(0xFF18181B),
                decoration: InputDecoration(
                  labelText: 'ক্যাটাগরি',
                  filled: true,
                  fillColor: const Color(0xFF09090B),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                items: kCategories
                    .where((c) => c != 'সব')
                    .map(
                      (c) => DropdownMenuItem(value: c, child: Text(c)),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setModalState(() => topic = val);
                },
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'পাবলিক', label: Text('🌍 পাবলিক')),
                  ButtonSegment(value: 'ফ্রেন্ডস', label: Text('🔒 ফ্রেন্ডস')),
                ],
                selected: {visibility},
                onSelectionChanged: (set) {
                  setModalState(() => visibility = set.first);
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: const Color(0xFF09090B),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    final title = titleCtrl.text.trim();
                    if (title.isEmpty) return;
                    final seats = createEmptySeats();
                    seats[0] = SeatModel(
                      seatNo: 1,
                      userId: 'me',
                      name: _userName,
                      isHost: true,
                      isMuted: false,
                      isSpeaking: true,
                      color: const Color(0xFF10B981),
                    );
                    final newRoom = RoomModel(
                      id: 'room-${DateTime.now().millisecondsSinceEpoch}',
                      title: title,
                      topic: topic,
                      visibility: visibility,
                      hostName: _userName,
                      listeners: 1,
                      seats: seats,
                      messages: [
                        ChatMessage(
                          id: 'init',
                          text: 'আপনি "$title" রুমটি চালু করেছেন।',
                          time: 'এখন',
                          isSystem: true,
                        ),
                      ],
                    );
                    setState(() => _rooms.insert(0, newRoom));
                    Navigator.pop(ctx);
                    _openRoom(newRoom);
                  },
                  child: const Text(
                    'রুম চালু করুন',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showProfileModal() {
    final nameCtrl = TextEditingController(text: _userName);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF18181B),
        title: const Text('আপনার প্রোফাইল', style: TextStyle(fontSize: 16)),
        content: TextField(
          controller: nameCtrl,
          maxLength: 24,
          decoration: const InputDecoration(
            labelText: 'ডিসপ্লে নাম',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('বাতিল'),
          ),
          FilledButton(
            onPressed: () {
              final next = nameCtrl.text.trim();
              if (next.isNotEmpty) {
                setState(() => _userName = next);
              }
              Navigator.pop(ctx);
            },
            child: const Text('সেভ করুন'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rooms = _filteredRooms;

    return Scaffold(
      backgroundColor: const Color(0xFF09090B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF09090B),
        surfaceTintColor: Colors.transparent,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF0D9488)],
                ),
              ),
              child: const Icon(Icons.radio_rounded, size: 19, color: Colors.white),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'আড্ডা রুম',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  'লাইভ অডিও চ্যাট',
                  style: TextStyle(fontSize: 10, color: Color(0xFFA1A1AA)),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _showProfileModal,
            icon: CircleAvatar(
              radius: 12,
              backgroundColor: const Color(0xFF10B981).withOpacity(0.2),
              child: Text(
                _userName.characters.first,
                style: const TextStyle(fontSize: 11, color: Color(0xFF6EE7B7)),
              ),
            ),
            label: Text(
              _userName,
              style: const TextStyle(fontSize: 12, color: Color(0xFFE4E4E7)),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Column(
          children: [
            const SizedBox(height: 6),
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                hintText: 'রুম, হোস্ট বা টপিক খুঁজুন...',
                filled: true,
                fillColor: const Color(0xFF18181B),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: Color(0xFF27272A)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: Color(0xFF27272A)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: kCategories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final cat = kCategories[idx];
                  final active = cat == _selectedCategory;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: active,
                    selectedColor: const Color(0xFF10B981),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      color: active ? const Color(0xFF09090B) : const Color(0xFFD4D4D8),
                      fontWeight: active ? FontWeight.bold : FontWeight.w500,
                    ),
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: rooms.isEmpty
                  ? const Center(
                      child: Text(
                        'কোনো রুম পাওয়া যায়নি',
                        style: TextStyle(color: Color(0xFFA1A1AA)),
                      ),
                    )
                  : ListView.separated(
                      itemCount: rooms.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, idx) {
                        final r = rooms[idx];
                        return InkWell(
                          onTap: () => _openRoom(r),
                          borderRadius: BorderRadius.circular(22),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF18181B),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: const Color(0xFF27272A),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF10B981)
                                            .withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        '● ${r.topic}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF6EE7B7),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      r.visibility == 'ফ্রেন্ডস'
                                          ? '🔒 ফ্রেন্ডস'
                                          : '🌍 পাবলিক',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFFA1A1AA),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  r.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'হোস্ট: ${r.hostName}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFA1A1AA),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${r.speakerCount}/8 স্পিকার',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFFD4D4D8),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.headphones_rounded,
                                          size: 15,
                                          color: Color(0xFF34D399),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${r.listeners}',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF10B981),
        foregroundColor: const Color(0xFF09090B),
        onPressed: _showCreateRoomModal,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'রুম খুলুন',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
