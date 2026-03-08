import 'package:chat_app/Database/DatabaseMethods.dart';
import 'package:chat_app/Screens/HomePAge.dart';
import 'package:chat_app/Screens/LoginScreen.dart';
import 'package:chat_app/Services/SharedPrefernces.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:random_string/random_string.dart';

class Chatscreen extends StatefulWidget {
  final String name, uername, email, pic;

  const Chatscreen({
    super.key,
    required this.name,
    required this.uername,
    required this.email,
    required this.pic,
  });

  @override
  State<Chatscreen> createState() => _ChatscreenState();
}

class _ChatscreenState extends State<Chatscreen> {
  TextEditingController messageController = TextEditingController();
  String? Name, Pic, userName, Email, messageId, chatRoomId;
  Stream? messageStream;

  mySharedPre() async {
    Name = await SharedPreferenceHelper().getUserName();
    Email = await SharedPreferenceHelper().getUserEmail();
    userName = await SharedPreferenceHelper().getUserName();

    // Verify current user from Firebase Auth (not just cache)
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      // User logged out, redirect to login
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => loginScreen()),
      );
      return;
    }

    Pic = await SharedPreferenceHelper().getUserPic();

    // 🛡️ Safeguard: Prevent creating chat with yourself
    if ((Email ?? '').toLowerCase() == (widget.email ?? '').toLowerCase()) {
      print('❌ ERROR: Attempting to create chat with same email!');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Homepage()),
      );
      return;
    }

    // Generate consistent chat room ID using emails with alphabetical sorting
    // NOTE: Chat room should already exist (created by tapping on search result)
    String myEmail = Email ?? '';
    String otherUserEmail = widget.email ?? '';
    chatRoomId = Databasemethods().getChatRoomId(myEmail, otherUserEmail);
    print('✓ Chat room ID generated: $chatRoomId');
    setState(() {});
  }

  onTheLoad() async {
    await mySharedPre();
    await getchatMessages();
    setState(() {});
  }


  addMessage(bool sendClicked) {
    if (messageController.text.trim().isNotEmpty) {
      String message = messageController.text;
      messageController.clear();

      DateTime time = DateTime.now();
      String formattedDate = DateFormat('h:mma').format(time);

      messageId ??= randomAlphaNumeric(10);

      Map<String, dynamic> messageMap = {
        'message': message,
        'sendBy': userName,
        'ts': formattedDate,
        'time': FieldValue.serverTimestamp(),
        'imgUrl': Pic,
      };

      Databasemethods().sendMessage(chatRoomId!, messageId!, messageMap).then((
        value,
      ) {
        Map<String, dynamic> lastMessageMap = {
          'lastMessage': message,
          'lastMessageTs': formattedDate,
          'time': FieldValue.serverTimestamp(),
          'lastMessageSendBy': userName,
        };

        Databasemethods().lastMessageSendupdate(chatRoomId!, lastMessageMap);

        if (sendClicked) {
          messageId = null;
        }
      });
    }
  }

  Widget chatMessageMap(String message, bool sendBy) {
    return Row(
      mainAxisAlignment: sendBy
          ? MainAxisAlignment.start
          : MainAxisAlignment.end,
      children: [
        Flexible(
          child: Container(
            padding: EdgeInsets.all(16),
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
                bottomLeft: sendBy ? Radius.circular(0) : Radius.circular(12),
                bottomRight: sendBy ? Radius.circular(12) : Radius.circular(0),
              ),
              color: sendBy ? Color(0xffafcaef) : Color(0xffb5b9bc),
            ),
            child: Text(message, style: TextStyle(fontSize: 16)),
          ),
        ),
      ],
    );
  }

  Widget chatMessage() {
    return StreamBuilder(
      stream: messageStream,
      builder: (context, AsyncSnapshot snapshot) {
        return snapshot.hasData
            ? ListView.builder(
                padding: EdgeInsets.only(top: 120, bottom: 20),
                itemCount: snapshot.data.docs.length,
                reverse: true,
                itemBuilder: (context, index) {
                  DocumentSnapshot documentSnapshot = snapshot.data.docs[index];
                  return chatMessageMap(
                    documentSnapshot['message'],
                    userName == documentSnapshot['sendBy'],
                  );
                },
              )
            : Center(child: CircularProgressIndicator());
      },
    );
  }

  @override
  void initState() {
    super.initState();
    onTheLoad();
  }

  getchatMessages() async {
    messageStream = await Databasemethods().getChatRoomMessages(chatRoomId!);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xff6d0793),
      body: Column(
        children: [
          // Top Bar
          SizedBox(height: 40),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => Homepage()),
                ),
              ),
              Text(
                widget.name,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          // Chat Area
          Expanded(
            child: Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  Expanded(child: chatMessage()),

                  // Message Field
                  Container(
                    margin: EdgeInsets.only(bottom: 10),
                    child: TextFormField(
                      controller: messageController,
                      decoration: InputDecoration(
                        hintText: "Type a message",
                        suffixIcon: IconButton(
                          icon: Icon(Icons.send),
                          onPressed: () => addMessage(true),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
