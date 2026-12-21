import 'dart:math';
import 'package:flutter/material.dart';
import 'package:zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';
import '../models/room_model.dart';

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
  // আপনার ZegoCloud AppID (সংখ্যা) এবং AppSign এখানে বসান
  static const int appID = 145297;
  static const String appSign = '612751183';

  late final String _userID;
  late final bool _isHost;

  @override
  void initState() {
    super.initState();
    _userID = 'u_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(999)}';
    _isHost = widget.room.seats.isNotEmpty && widget.room.seats[0].userId == 'me';
  }

  @override
  Widget build(BuildContext context) {
    final safeRoomId = widget.room.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
    return SafeArea(
      child: ZegoUIKitPrebuiltLiveAudioRoom(
        appID: appID,
        appSign: appSign,
        userID: _userID,
        userName: widget.userName,
        roomID: safeRoomId.isEmpty ? 'adda1' : safeRoomId,
        config: _isHost
            ? ZegoUIKitPrebuiltLiveAudioRoomConfig.host()
            : ZegoUIKitPrebuiltLiveAudioRoomConfig.audience(),
      ),
    );
  }
}
