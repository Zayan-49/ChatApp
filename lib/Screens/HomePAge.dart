import 'package:chat_app/Database/DatabaseMethods.dart';
import 'package:chat_app/Screens/ChatScreen.dart';
import 'package:chat_app/Services/SharedPrefernces.dart';
import 'package:chat_app/Widgets/app_drawer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class Homepage extends StatefulWidget {
  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  String? name, pic, userName, email;
  Stream? chatRoomStream;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // ...existing code...

  Widget ChatRoomList() {
    return StreamBuilder(
      stream: chatRoomStream,
      builder: (context, AsyncSnapshot snapshot) {
        return snapshot.hasData
            ? ListView.builder(
                itemBuilder: (context, index) {
                  DocumentSnapshot documentSnapshot = snapshot.data.docs[index];
                  return chatRoomList(
                    chatRoomId: documentSnapshot.id,
                    myUserName: userName!,
                    lastMessage: documentSnapshot['lastMessage'] ?? '',
                    time: documentSnapshot['lastMessageTs'] ?? '',
                    myEmail: email!,
                  );
                },
                shrinkWrap: true,
                itemCount: snapshot.data.docs.length,
              )
            : CircularProgressIndicator();
      },
    );
  }

  mySharedPre() async {
    name = await SharedPreferenceHelper().getUserPDisplayName();
    email = await SharedPreferenceHelper().getUserEmail();
    userName = await SharedPreferenceHelper().getUserName();
    setState(() {});
  }

  onTheLoad() async {
    // Load user data first, then get chat rooms
    await mySharedPre();
    chatRoomStream = await Databasemethods().getChatRoom();
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    onTheLoad();
  }

  bool search = false;

  var queryResultSet = [];
  var tempSearchStore = [];

  @override
  Widget build(BuildContext context) {
    initiateSearch(value) {
      if (value.isEmpty) {
        setState(() {
          queryResultSet = [];
          tempSearchStore = [];
        });
      }
      setState(() {
        search = true;
      });
      var getCapitalizeLatter =
          value.substring(0, 1).toUpperCase() + value.substring(1);
      if (queryResultSet.isEmpty && value.length == 1) {
        Databasemethods().searchUserName(value).then((QuerySnapshot docs) {
          for (int i = 0; i < docs.docs.length; ++i) {
            queryResultSet.add(docs.docs[i].data());
          }
        });
      } else {
        tempSearchStore = [];
        queryResultSet.forEach((element) {
          if (element['username'].startsWith(getCapitalizeLatter)) {
            setState(() {
              tempSearchStore.add(element);
            });
          }
        });
      }
      ;
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Color(0xff6d0793),
      drawer: AppDrawer(),
      appBar: AppBar(
        backgroundColor: Color(0xff6d0793),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu, color: Colors.white),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        title: Text(
          'ChatUp',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        color: Color(0xff6d0793),
        child: Column(
          children: [
            // ...existing code...
            Container(
              margin: EdgeInsets.only(top: 0, left: 20, right: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  search
                      ? Expanded(
                          child: TextFormField(
                            onChanged: (value) {
                              initiateSearch(value.toUpperCase());
                            },
                            style: TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Search User',
                              hintStyle: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        )
                      : Text(
                          'ChatUp',
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                  GestureDetector(
                    onTap: () {
                      search = true;
                      setState(() {});
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        color: Color(0xff490167),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: search
                            ? GestureDetector(
                                onTap: () {
                                  search = false;
                                  setState(() {});
                                },
                                child: Icon(
                                  Icons.exit_to_app,
                                  color: Colors.grey,
                                ),
                              )
                            : Icon(Icons.search, color: Colors.grey),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 22),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(20),
                    topLeft: Radius.circular(20),
                  ),
                  color: Colors.white,
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 20, left: 20, right: 15),
                  child: Column(
                    children: [
                      search
                          ? Expanded(
                              child: ListView(
                                shrinkWrap: true,
                                primary: false,
                                padding: EdgeInsets.all(12),
                                children: tempSearchStore.map((element) {
                                  return bulidSearchView(element);
                                }).toList(),
                              ),
                            )
                          : Expanded(
                              child: Column(
                                children: [
                                  ChatRoomList(),
                                ],
                              ),
                            ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget bulidSearchView(data) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 20),
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(10),
        child: GestureDetector(
          onTap: () async {
            search = false;
            setState(() {});

            // Generate consistent chat room ID using emails with alphabetical sorting
            String myEmail = email ?? '';
            String otherUserEmail = data['Email'] ?? '';

            // 🛡️ Safeguard: Prevent creating chat room with yourself
            if (myEmail.toLowerCase() == otherUserEmail.toLowerCase()) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Cannot create chat with yourself!')),
              );
              return;
            }

            // Generate chat room ID (includes UPPERCASE normalization)
            var chatRoomId = Databasemethods().getChatRoomId(myEmail, otherUserEmail);

            // Normalize emails to UPPERCASE for Firestore storage consistency
            Map<String, dynamic> getUserChatRoomInfo = {
              'users': [myEmail.toUpperCase(), otherUserEmail.toUpperCase()],
            };

            print('🔄 Creating chat room: $chatRoomId with users: ${getUserChatRoomInfo['users']}');

            try {
              await Databasemethods().getCharRoom(
                chatRoomId,
                getUserChatRoomInfo,
              );
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Chatscreen(
                    name: data['Name'],
                    uername: data['username'],
                    email: data['Email'],
                    pic: 'n',
                  ),
                ),
              );
            } on FirebaseException catch (e) {
              print(e);
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(100),
                    child: Image.asset('assets/images/profile.jpg', height: 60),
                  ),
                  SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10),
                      Text(
                        data['Name'],
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        data['username'],
                        style: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class chatRoomList extends StatefulWidget {
  final String chatRoomId, myUserName, lastMessage, time, myEmail;

  const chatRoomList({
    super.key,
    required this.chatRoomId,
    required this.myUserName,
    required this.lastMessage,
    required this.time,
    required this.myEmail,
  });

  @override
  State<chatRoomList> createState() => _chatRoomListState();
}

class _chatRoomListState extends State<chatRoomList> {
  late Future<DocumentSnapshot> userDataFuture;

  @override
  void initState() {
    super.initState();
    userDataFuture = _getUserData();
  }

  Future<DocumentSnapshot> _getUserData() async {
    List<String> emails = widget.chatRoomId.split('_');
    String myEmailUpper = widget.myEmail.toUpperCase();
    String otherEmail = emails.firstWhere((email) => email != myEmailUpper);
    return await Databasemethods().getUserByEmail(otherEmail);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: userDataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            margin: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: Container(
                    height: 65,
                    width: 65,
                    color: Colors.grey[300],
                    child: Icon(Icons.person, color: Colors.grey),
                  ),
                ),
                SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 10),
                    Text(
                      'Loading...',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      widget.lastMessage,
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                Spacer(),
                Text(
                  widget.time,
                  style: TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          );
        } else if (snapshot.hasError) {
          return Container(
            margin: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Text('Error loading user data'),
          );
        } else if (snapshot.hasData) {
          var userData = snapshot.data!.data() as Map<String, dynamic>;
          String name = userData['Name'] ?? 'Unknown';
          String userProfilePic = userData['pic'] ?? '';

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Chatscreen(
                    name: name,
                    uername: userData['username'] ?? '',
                    email: userData['Email'] ?? '',
                    pic: userProfilePic,
                  ),
                ),
              );
            },
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: CachedNetworkImage(
                      imageUrl: userProfilePic,
                      height: 65,
                      width: 65,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[300],
                        child: Icon(Icons.person, color: Colors.grey),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey[300],
                        child: Icon(Icons.person, color: Colors.grey),
                      ),
                    ),
                  ),
                  SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10),
                      Text(
                        name,
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        widget.lastMessage,
                        style: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  Spacer(),
                  Text(
                    widget.time,
                    style: TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          );
        } else {
          return Container();
        }
      },
    );
  }
}
