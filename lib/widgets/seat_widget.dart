import 'package:flutter/material.dart';
import '../models/room_model.dart';

class SeatWidget extends StatelessWidget {
  const SeatWidget({
    super.key,
    required this.seat,
    required this.isMe,
    required this.onTap,
  });

  final SeatModel seat;
  final bool isMe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (!seat.isOccupied) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF111114),
                border: Border.all(
                  color: const Color(0xFF3F3F46),
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Color(0xFF71717A),
                size: 26,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'সিট ${seat.seatNo}',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF71717A),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      );
    }

    final name = seat.name ?? 'ইউজার';
    final initial = name.trim().isNotEmpty ? name.trim().characters.first : 'আ';
    final speaking = seat.isSpeaking && !seat.isMuted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [seat.color, seat.color.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: speaking
                        ? const Color(0xFF10B981)
                        : isMe
                            ? const Color(0xFF34D399)
                            : const Color(0xFF3F3F46),
                    width: speaking ? 3 : 2,
                  ),
                  boxShadow: speaking
                      ? [
                          BoxShadow(
                            color: const Color(0xFF10B981).withOpacity(0.45),
                            blurRadius: 14,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              if (seat.isHost)
                Positioned(
                  top: -4,
                  left: -4,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF59E0B),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Text('👑', style: TextStyle(fontSize: 11)),
                  ),
                ),
              Positioned(
                bottom: -2,
                right: -2,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: seat.isMuted
                        ? const Color(0xFF27272A)
                        : const Color(0xFF10B981),
                    border: Border.all(
                      color: const Color(0xFF18181B),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    seat.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                    size: 13,
                    color: seat.isMuted
                        ? const Color(0xFFFB7185)
                        : const Color(0xFF09090B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            name,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isMe ? const Color(0xFF6EE7B7) : const Color(0xFFE4E4E7),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
