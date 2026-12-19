import 'package:flutter/material.dart';
import '../models/room_model.dart';

const List<String> kCategories = [
  'সব',
  'আড্ডা',
  'গান',
  'টেক',
  'ইসলামিক',
  'গেমিং',
];

const List<Color> kAvatarColors = [
  Color(0xFF10B981),
  Color(0xFF6366F1),
  Color(0xFFF43F5E),
  Color(0xFFF59E0B),
  Color(0xFF8B5CF6),
  Color(0xFF06B6D4),
];

List<SeatModel> createEmptySeats() {
  return List.generate(8, (i) => SeatModel(seatNo: i + 1));
}

List<RoomModel> createInitialRooms() {
  final r1Seats = createEmptySeats();
  r1Seats[0] = SeatModel(
    seatNo: 1,
    userId: 'u1',
    name: 'রাফি আহমেদ',
    isHost: true,
    isMuted: false,
    isSpeaking: true,
    color: kAvatarColors[0],
  );
  r1Seats[1] = SeatModel(
    seatNo: 2,
    userId: 'u2',
    name: 'তানিয়া',
    isMuted: false,
    isSpeaking: false,
    color: kAvatarColors[2],
  );
  r1Seats[2] = SeatModel(
    seatNo: 3,
    userId: 'u3',
    name: 'সাকিব',
    isMuted: true,
    isSpeaking: false,
    color: kAvatarColors[1],
  );

  final r2Seats = createEmptySeats();
  r2Seats[0] = SeatModel(
    seatNo: 1,
    userId: 'u4',
    name: 'নুসরাত জাহান',
    isHost: true,
    isMuted: false,
    isSpeaking: true,
    color: kAvatarColors[4],
  );
  r2Seats[1] = SeatModel(
    seatNo: 2,
    userId: 'u5',
    name: 'আরিফ',
    isMuted: true,
    isSpeaking: false,
    color: kAvatarColors[3],
  );

  final r3Seats = createEmptySeats();
  r3Seats[0] = SeatModel(
    seatNo: 1,
    userId: 'u6',
    name: 'তানভীর',
    isHost: true,
    isMuted: false,
    isSpeaking: false,
    color: kAvatarColors[5],
  );
  r3Seats[1] = SeatModel(
    seatNo: 2,
    userId: 'u7',
    name: 'ইমরান',
    isMuted: false,
    isSpeaking: true,
    color: kAvatarColors[1],
  );

  final r4Seats = createEmptySeats();
  r4Seats[0] = SeatModel(
    seatNo: 1,
    userId: 'u8',
    name: 'হাসান মাহমুদ',
    isHost: true,
    isMuted: false,
    isSpeaking: true,
    color: kAvatarColors[0],
  );

  return [
    RoomModel(
      id: 'room-1',
      title: 'রাতের আড্ডা ও গল্প',
      topic: 'আড্ডা',
      visibility: 'পাবলিক',
      hostName: 'রাফি আহমেদ',
      listeners: 42,
      seats: r1Seats,
      messages: [
        ChatMessage(
          id: 'm1',
          author: 'রাফি আহমেদ',
          role: 'হোস্ট',
          text: 'সবাইকে স্বাগতম! কেমন আছেন সবাই?',
          time: '22:02',
        ),
        ChatMessage(
          id: 'm2',
          author: 'তানিয়া',
          role: 'স্পিকার',
          text: 'আলহামদুলিল্লাহ ভালো, আজকের আড্ডা জমে উঠুক!',
          time: '22:03',
        ),
      ],
    ),
    RoomModel(
      id: 'room-2',
      title: 'বাংলা গানের আসর',
      topic: 'গান',
      visibility: 'পাবলিক',
      hostName: 'নুসরাত জাহান',
      listeners: 68,
      seats: r2Seats,
      messages: [
        ChatMessage(
          id: 'm3',
          author: 'নুসরাত জাহান',
          role: 'হোস্ট',
          text: 'পছন্দের গানের রিকোয়েস্ট চ্যাটে লিখে দিন 🎶',
          time: '21:50',
        ),
      ],
    ),
    RoomModel(
      id: 'room-3',
      title: 'AI ও অ্যাপ ডেভেলপমেন্ট আড্ডা',
      topic: 'টেক',
      visibility: 'পাবলিক',
      hostName: 'তানভীর',
      listeners: 29,
      seats: r3Seats,
      messages: [
        ChatMessage(
          id: 'm4',
          author: 'তানভীর',
          role: 'হোস্ট',
          text: 'Flutter নাকি React Native—কে কোনটা ব্যবহার করছেন?',
          time: '21:40',
        ),
        ChatMessage(
          id: 'm5',
          author: 'ইমরান',
          role: 'স্পিকার',
          text: 'অডিও রুমের জন্য ZegoCloud ও Flutter একসাথে খুব ভালো কাজ করে।',
          time: '21:41',
        ),
      ],
    ),
    RoomModel(
      id: 'room-4',
      title: 'রাত ১০টার ইসলামিক আলোচনা',
      topic: 'ইসলামিক',
      visibility: 'পাবলিক',
      hostName: 'হাসান মাহমুদ',
      listeners: 53,
      seats: r4Seats,
      messages: [
        ChatMessage(
          id: 'm6',
          author: 'হাসান মাহমুদ',
          role: 'হোস্ট',
          text: 'আসসালামু আলাইকুম, কিছুক্ষণের মধ্যে মূল আলোচনা শুরু হবে।',
          time: '22:00',
        ),
      ],
    ),
  ];
}
