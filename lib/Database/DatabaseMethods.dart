import 'package:chat_app/Services/SharedPrefernces.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Databasemethods {
  Future addUserDetail(Map<String, dynamic> userDetail, String id) async {
    return await FirebaseFirestore.instance
        .collection('user')
        .doc(id)
        .set(userDetail);
  }

  Future<QuerySnapshot> getUserDetail(String email) async {
    return await FirebaseFirestore.instance
        .collection('user')
        .where('Email', isEqualTo: email.toLowerCase())
        .get();
  }

  Future<QuerySnapshot> searchUserName(String username) async {
    return await FirebaseFirestore.instance
        .collection('user')
        .where('Key', isEqualTo: username.substring(0, 1).toUpperCase())
        .get();
  }

  /// Creates a chat room only if it doesn't exist.
  /// Should ONLY be called when user explicitly taps on another user's profile.
  /// Includes safeguards to prevent creating chat rooms with the same user.
  Future<bool> getCharRoom(String chatRoomId, Map<String, dynamic> chatRoomInfoMap) async {
    // Normalize emails to UPPERCASE for consistency with query logic
    final List<dynamic> users = (chatRoomInfoMap['users'] ?? [])
        .map((email) => email.toString().toUpperCase())
        .toList();

    // Safeguard: Prevent creating chat room with same user
    if (users.length < 2 || users[0] == users[1]) {
      print('❌ ERROR: Cannot create chat room with same user. Users: $users');
      return false;
    }

    final snapshot = await FirebaseFirestore.instance
        .collection('ChatRoom')
        .doc(chatRoomId)
        .get();

    if (snapshot.exists) {
      print('✓ Chat room already exists: $chatRoomId');
      return true;
    } else {
      print('✓ Creating new chat room: $chatRoomId with users: $users');

      // Add timestamp to chat room info for tracking
      Map<String, dynamic> enrichedChatRoomInfo = {
        ...chatRoomInfoMap,
        'users': users,  // Store normalized emails
        'createdAt': FieldValue.serverTimestamp(),
        'lastMessage': '',
        'lastMessageTs': '',
        'time': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection('ChatRoom')
          .doc(chatRoomId)
          .set(enrichedChatRoomInfo);

      return true;
    }
  }

  Future sendMessage(
    String chatroomId,
    String messageId,
    Map<String, dynamic> messageInfo,
  ) async {
    return FirebaseFirestore.instance
        .collection('ChatRoom')
        .doc(chatroomId)
        .collection('Chats')
        .doc(messageId)
        .set(messageInfo);
  }

  lastMessageSendupdate(
    String chatroomId,

    Map<String, dynamic> lastMessageInfo,
  ) async {
    return FirebaseFirestore.instance
        .collection('ChatRoom')
        .doc(chatroomId)
        .update(lastMessageInfo);
  }

  Stream<QuerySnapshot> getChatRoomMessages(String chatRoomId) {
    return FirebaseFirestore.instance
        .collection('ChatRoom')
        .doc(chatRoomId)
        .collection('Chats')
        .orderBy('time', descending: true)
        .snapshots();
  }

  Future<QuerySnapshot> getUserInfo(String username) async {
    return await FirebaseFirestore.instance
        .collection('user')
        .where('username', isEqualTo: username)
        .get();
  }

  Future<Stream<QuerySnapshot>> getChatRoom() async {
    String? myEmail = await SharedPreferenceHelper().getUserEmail();

    // Normalize email to UPPERCASE to match Firestore data
    String normalizedEmail = myEmail!.toUpperCase();
    print('📧 getChatRoom() - Querying with email: $normalizedEmail');

    return FirebaseFirestore.instance
        .collection('ChatRoom')
        .where('users', arrayContains: normalizedEmail)
        .orderBy('time', descending: true)
        .snapshots();
  }

  /// Generate a consistent chat room ID from two emails.
  /// Converts emails to lowercase for sorting, then to UPPERCASE for storage to ensure
  /// that UserA_UserB and UserB_UserA always produce the same chat room ID.
  /// This prevents duplicate chat rooms for the same users.
  ///
  /// Example: getChatRoomId('ZAYAN@GMAIL.COM', 'AMAAN@GMAIL.COM')
  /// → both emails to lowercase: ['zayan@gmail.com', 'amaan@gmail.com']
  /// → sort alphabetically: ['amaan@gmail.com', 'zayan@gmail.com']
  /// → return: 'AMAAN@GMAIL.COM_ZAYAN@GMAIL.COM'
  String getChatRoomId(String email1, String email2) {
    // Convert both emails to lowercase for sorting to avoid case-sensitivity issues
    List<String> emails = [email1.toLowerCase(), email2.toLowerCase()];
    // Sort alphabetically
    emails.sort();
    // Return concatenated string with underscore, converted to UPPERCASE for consistency
    return "${emails[0].toUpperCase()}_${emails[1].toUpperCase()}";
  }

  Future updateUserProfile(String userId, Map<String, dynamic> updates) async {
    return await FirebaseFirestore.instance
        .collection('user')
        .doc(userId)
        .update(updates);
  }

  Future<DocumentSnapshot> getUserByEmail(String email) async {
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('user')
        .where('Email', isEqualTo: email.toLowerCase())
        .get();
    if (snapshot.docs.isNotEmpty) {
      return snapshot.docs.first;
    } else {
      throw Exception('User not found');
    }
  }
}
