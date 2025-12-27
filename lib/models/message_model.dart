import 'package:intl/intl.dart';

enum MessageType { sender, receiver }

class Message {
  final String id;
  final String text;
  final DateTime timestamp;
  final MessageType type;
  final String userId;
  final bool isSent;

  Message({
    required this.id,
    required this.text,
    required this.timestamp,
    required this.type,
    required this.userId,
    this.isSent = true,
  });

  String get timeFormatted => DateFormat('h:mm a').format(timestamp);
  String get dateFormatted => DateFormat('MMM d, yyyy').format(timestamp);
}