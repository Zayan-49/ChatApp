import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/Screens/EditProfileScreen.dart';
import 'package:chat_app/Screens/LoginScreen.dart';
import 'package:chat_app/Services/SharedPrefernces.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  String _userName = '';
  String _userEmail = '';
  String _userPic = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final name = await SharedPreferenceHelper().getUserPDisplayName();
    final email = await SharedPreferenceHelper().getUserEmail();
    final pic = await SharedPreferenceHelper().getUserPic();

    setState(() {
      _userName = name ?? 'User';
      _userEmail = email ?? '';
      _userPic = pic ?? '';
    });
  }

  Future<void> _logout() async {
    try {
      // Sign out from Firebase
      await FirebaseAuth.instance.signOut();

      // Clear all local cached data
      await SharedPreferenceHelper().clearAllUserData();

      // Navigate to LoginScreen and remove all previous routes
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => loginScreen()),
          (Route<dynamic> route) => false,
        );
      }
    } catch (e) {
      print('Logout error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error logging out: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // User Account Drawer Header
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              color: Color(0xFF2f30fe),
            ),
            accountName: Text(
              _userName,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            accountEmail: Text(
              _userEmail,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
            currentAccountPicture: CircleAvatar(
              radius: 40,
              backgroundColor: Colors.white,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: CachedNetworkImage(
                  width: 100, // Width aur height lazmi dein taake BoxFit sahi kaam kare
                  height: 100,
                  fit: BoxFit.cover,
                  imageUrl: _userPic,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[300],
                    child: Icon(
                      Icons.person,
                      color: Color(0xFF2f30fe),
                      size: 40,
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[300],
                    child: Icon(
                      Icons.person,
                      color: Color(0xFF2f30fe),
                      size: 40,
                    ),
                  ),

                ),
              ),
            ),
          ),

          // Divider
          Divider(),

          // Edit Profile ListTile
          ListTile(
            leading: Icon(Icons.edit, color: Color(0xFF2f30fe)),
            title: Text(
              'Edit Profile',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EditProfileScreen()),
              ).then((_) {
                // Reload user data after returning from edit screen
                _loadUserData();
              });
            },
          ),

          // Logout ListTile
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red),
            title: Text(
              'Logout',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.red,
              ),
            ),
            onTap: () {
              // Show confirmation dialog before logout
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Confirm Logout'),
                  content: Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _logout();
                      },
                      child: Text('Logout', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
