import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Message model for chat
class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime timestamp;
  final bool isRead;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
    this.isRead = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json, String id) {
    return ChatMessage(
      id: id,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      text: json['text'] as String,
      timestamp: (json['timestamp'] as Timestamp).toDate(),
      isRead: json['isRead'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'isRead': isRead,
    };
  }
}

/// Service for real-time chat using Firebase Firestore
class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  /// Get current user name
  String get currentUserName => _auth.currentUser?.displayName ?? 'You';

  /// Get chat room ID between two users
  String _getChatRoomId(String userId1, String userId2) {
    // Sort IDs to ensure consistent room ID regardless of order
    final ids = [userId1, userId2]..sort();
    return 'chat_${ids[0]}_${ids[1]}';
  }

  /// Get real-time stream of messages in a chat room
  Stream<List<ChatMessage>> getChatMessages(String volunteerId) {
    if (currentUserId == null) {
      return Stream.value([]);
    }

    final chatRoomId = _getChatRoomId(currentUserId!, volunteerId);

    try {
      return _firestore
          .collection('chats')
          .doc(chatRoomId)
          .collection('messages')
          .orderBy('timestamp', descending: false)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          return ChatMessage.fromJson(doc.data(), doc.id);
        }).toList();
      }).handleError((error) {
        print('Error in chat messages stream: $error');
        return <ChatMessage>[];
      });
    } catch (e) {
      print('Failed to create chat messages stream: $e');
      return Stream.value(<ChatMessage>[]);
    }
  }

  /// Send a message in a chat room
  Future<void> sendMessage({
    required String volunteerId,
    required String volunteerName,
    required String text,
  }) async {
    if (currentUserId == null) {
      throw Exception('User not authenticated');
    }

    if (text.trim().isEmpty) {
      throw Exception('Message cannot be empty');
    }

    try {
      final chatRoomId = _getChatRoomId(currentUserId!, volunteerId);
      final now = DateTime.now();

      // Add message to messages subcollection
      await _firestore
          .collection('chats')
          .doc(chatRoomId)
          .collection('messages')
          .add({
        'senderId': currentUserId,
        'senderName': currentUserName,
        'text': text.trim(),
        'timestamp': Timestamp.fromDate(now),
        'isRead': false,
      });

      // Update chat room metadata
      await _firestore.collection('chats').doc(chatRoomId).set({
        'participants': [currentUserId, volunteerId],
        'participantNames': {
          currentUserId: currentUserName,
          volunteerId: volunteerName,
        },
        'lastMessage': text.trim(),
        'lastMessageTime': Timestamp.fromDate(now),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to send message: ${e.toString()}');
    }
  }

  /// Mark messages as read
  Future<void> markMessagesAsRead(String volunteerId) async {
    if (currentUserId == null) return;

    try {
      final chatRoomId = _getChatRoomId(currentUserId!, volunteerId);
      final snapshot = await _firestore
          .collection('chats')
          .doc(chatRoomId)
          .collection('messages')
          .where('senderId', isNotEqualTo: currentUserId)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      print('Error marking messages as read: $e');
    }
  }

  /// Get unread message count for a chat
  Future<int> getUnreadCount(String volunteerId) async {
    if (currentUserId == null) return 0;

    try {
      final chatRoomId = _getChatRoomId(currentUserId!, volunteerId);
      final snapshot = await _firestore
          .collection('chats')
          .doc(chatRoomId)
          .collection('messages')
          .where('senderId', isNotEqualTo: currentUserId)
          .where('isRead', isEqualTo: false)
          .get();

      return snapshot.docs.length;
    } catch (e) {
      print('Error getting unread count: $e');
      return 0;
    }
  }
}
