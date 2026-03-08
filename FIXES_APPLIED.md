# Firestore Email Normalization & Chat Room ID Fixes

## Issues Fixed

### 1. **Email Case-Sensitivity in Firestore Query** ✅
**Problem:** Recent chats were not showing up because emails in SharedPreferences were stored differently than in Firestore (UPPERCASE vs mixed case).

**Solution in `DatabaseMethods.dart` - `getChatRoom()` method:**
```dart
// Before:
return FirebaseFirestore.instance
    .collection('ChatRoom')
    .orderBy('time', descending: true)
    .where('users', arrayContains: myEmail!)
    .snapshots();

// After:
String normalizedEmail = myEmail!.toUpperCase();
print('📧 getChatRoom() - Querying with email: $normalizedEmail');

return FirebaseFirestore.instance
    .collection('ChatRoom')
    .where('users', arrayContains: normalizedEmail)
    .orderBy('time', descending: true)
    .snapshots();
```

**Key Changes:**
- Normalize email to `.toUpperCase()` before using in `arrayContains` query
- Fixed query order: `where()` must come before `orderBy()` in Firestore
- Added debug print to verify the correct email is being queried

---

### 2. **Duplicate Chat Room IDs (ZAYAN_AMAAN vs AMAAN_ZAYAN)** ✅
**Problem:** Same two users could have multiple chat rooms because IDs weren't consistently sorted.

**Solution in `DatabaseMethods.dart` - `getChatRoomId()` method:**
```dart
// Algorithm:
// 1. Convert both emails to lowercase
// 2. Sort alphabetically
// 3. Join with underscore and convert to UPPERCASE

String getChatRoomId(String email1, String email2) {
    List<String> emails = [email1.toLowerCase(), email2.toLowerCase()];
    emails.sort();  // Alphabetical sorting
    return "${emails[0].toUpperCase()}_${emails[1].toUpperCase()}";
}

// Example:
// getChatRoomId('ZAYAN@GMAIL.COM', 'AMAAN@GMAIL.COM')
// → Result: 'AMAAN@GMAIL.COM_ZAYAN@GMAIL.COM'
//
// getChatRoomId('AMAAN@GMAIL.COM', 'ZAYAN@GMAIL.COM')
// → Result: 'AMAAN@GMAIL.COM_ZAYAN@GMAIL.COM'  // SAME!
```

**Key Changes:**
- Lowercase for sorting (case-insensitive comparison)
- Sort the array alphabetically
- Convert result to UPPERCASE for consistency with Firestore data
- Now both users will always get the same chat room ID

---

### 3. **Email Normalization When Creating Chat Rooms** ✅
**Problem:** Users array was stored with mixed-case emails, causing query mismatches.

**Solution in `DatabaseMethods.dart` - `getCharRoom()` method:**
```dart
// Normalize all emails to UPPERCASE before storing
final List<dynamic> users = (chatRoomInfoMap['users'] ?? [])
    .map((email) => email.toString().toUpperCase())
    .toList();

// Store normalized emails in Firestore
Map<String, dynamic> enrichedChatRoomInfo = {
    ...chatRoomInfoMap,
    'users': users,  // Store normalized emails
    'createdAt': FieldValue.serverTimestamp(),
    'lastMessage': '',
    'lastMessageTs': '',
    'time': FieldValue.serverTimestamp(),
};
```

**Key Changes:**
- Map over users array and convert each email to UPPERCASE
- Store normalized emails in Firestore
- Ensures all emails are in consistent format for queries

---

### 4. **Updated Chat Room Creation in Homepage** ✅
**Problem:** When searching for users, the emails weren't being normalized before sending to database.

**Solution in `HomePAge.dart` - `bulidSearchView()` method:**
```dart
// Generate chat room ID (includes UPPERCASE normalization)
var chatRoomId = Databasemethods().getChatRoomId(myEmail, otherUserEmail);

// Normalize emails to UPPERCASE for Firestore storage consistency
Map<String, dynamic> getUserChatRoomInfo = {
    'users': [myEmail.toUpperCase(), otherUserEmail.toUpperCase()],
};

print('🔄 Creating chat room: $chatRoomId with users: ${getUserChatRoomInfo['users']}');

await Databasemethods().getCharRoom(
    chatRoomId,
    getUserChatRoomInfo,
);
```

**Key Changes:**
- Explicitly call `.toUpperCase()` on both emails
- Added debug print to verify chat room creation
- Consistent with Firestore data format (ALL CAPS)

---

## Firestore Structure (Expected)

Your Firestore `ChatRoom` collection should now have documents like:
```
ChatRoom/
├── AMAAN@GMAIL.COM_ZAYAN@GMAIL.COM
│   ├── users: ["AMAAN@GMAIL.COM", "ZAYAN@GMAIL.COM"]
│   ├── time: <timestamp>
│   ├── lastMessage: "message text"
│   ├── lastMessageTs: "1234567890"
│   └── Chats/
│       ├── message1...
│       └── message2...
```

---

## Testing Checklist

- [ ] Login with Account A (e.g., AMAAN@GMAIL.COM)
- [ ] Search and tap on Account B user to create chat
- [ ] Verify recent chats list shows the chat
- [ ] Logout and login with Account B (e.g., ZAYAN@GMAIL.COM)
- [ ] Verify the SAME chat appears (no duplicates)
- [ ] Search for Account A user and tap to chat
- [ ] Verify only ONE chat room exists (not AMAAN_ZAYAN and ZAYAN_AMAAN)
- [ ] Send a message and verify it appears in both accounts

---

## Console Debug Logs

You should see these debug prints when testing:

```
📧 getChatRoom() - Querying with email: AMAAN@GMAIL.COM
🔄 Creating chat room: AMAAN@GMAIL.COM_ZAYAN@GMAIL.COM with users: [AMAAN@GMAIL.COM, ZAYAN@GMAIL.COM]
✓ Chat room already exists: AMAAN@GMAIL.COM_ZAYAN@GMAIL.COM
```

---

## Files Modified

1. **DatabaseMethods.dart**
   - `getChatRoom()` - Added email normalization to UPPERCASE
   - `getCharRoom()` - Normalize users array before storing
   - `getChatRoomId()` - Ensure UPPERCASE output with sorted emails

2. **HomePAge.dart**
   - `bulidSearchView()` - Normalize emails to UPPERCASE when creating chat room


