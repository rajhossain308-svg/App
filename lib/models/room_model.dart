import 'package:flutter/material.dart';

class SeatModel {
  SeatModel({
    required this.seatNo,
    this.userId,
    this.name,
    this.isHost = false,
    this.isMuted = true,
    this.isSpeaking = false,
    this.color = const Color(0xFF10B981),
  });

  final int seatNo;
  String? userId;
  String? name;
  bool isHost;
  bool isMuted;
  bool isSpeaking;
  Color color;

  bool get isOccupied => userId != null;

  void clear() {
    userId = null;
    name = null;
    isHost = false;
    isMuted = true;
    isSpeaking = false;
  }
}

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.text,
    required this.time,
    this.author,
    this.role = 'শ্রোতা',
    this.isSystem = false,
  });

  final String id;
  final String text;
  final String time;
  final String? author;
  final String role;
  final bool isSystem;
}

class RoomModel {
  RoomModel({
    required this.id,
    required this.title,
    required this.topic,
    required this.visibility,
    required this.hostName,
    required this.listeners,
    required this.seats,
    required this.messages,
    this.handRaised = false,
  });

  final String id;
  final String title;
  final String topic;
  final String visibility;
  final String hostName;
  int listeners;
  final List<SeatModel> seats;
  final List<ChatMessage> messages;
  bool handRaised;

  int get speakerCount => seats.where((s) => s.isOccupied).length;
}
