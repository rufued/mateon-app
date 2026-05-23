import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import '../models/chat_message.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String> createChatRoom(List<String> userIds) async {
    final doc = await _db.collection(FirestoreCollections.chats).add({
      'members': userIds,
      'createdAt': FieldValue.serverTimestamp(),
      'lastMessage': '',
    });
    return doc.id;
  }

  Stream<List<ChatMessage>> watchMessages(String chatId) {
    return _db
        .collection(FirestoreCollections.chats)
        .doc(chatId)
        .collection(FirestoreCollections.messages)
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(ChatMessage.fromDoc).toList());
  }

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String text,
  }) async {
    final chatRef = _db.collection(FirestoreCollections.chats).doc(chatId);
    await chatRef.collection(FirestoreCollections.messages).add({
      'senderId': senderId,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await chatRef.update({
      'lastMessage': text,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
