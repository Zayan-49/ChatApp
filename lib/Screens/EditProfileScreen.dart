import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/Database/DatabaseMethods.dart';
import 'package:chat_app/Services/SharedPrefernces.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends StatefulWidget {
  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController nameController = TextEditingController();
  File? _imageFile;
  String? _imageUrl;
  bool _isUploading = false;
  String? userId;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    String? name = await SharedPreferenceHelper().getUserPDisplayName();
    String? pic = await SharedPreferenceHelper().getUserPic();
    userId = await SharedPreferenceHelper().getUserId();

    setState(() {
      nameController.text = name ?? '';
      _imageUrl = pic;
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<String?> _uploadImageToCloudinary(File imageFile) async {
    final cloudinary = CloudinaryPublic('da9ihuzrp', 'chat_app_preset', cache: false);
    try {
      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(imageFile.path, resourceType: CloudinaryResourceType.Image),
      );
      return response.secureUrl;
    } catch (e) {
      print('Upload failed: $e');
      return null;
    }
  }

  Future<void> _updateProfile() async {
    if (userId == null) return;

    setState(() {
      _isUploading = true;
    });

    String? newImageUrl = _imageUrl;
    if (_imageFile != null) {
      newImageUrl = await _uploadImageToCloudinary(_imageFile!);
      if (newImageUrl == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload image')),
        );
        setState(() {
          _isUploading = false;
        });
        return;
      }
    }

    Map<String, dynamic> updates = {
      'Name': nameController.text,
      'pic': newImageUrl,
    };

    try {
      await Databasemethods().updateUserProfile(userId!, updates);
      await SharedPreferenceHelper().saveUserDisplayNAme(nameController.text);
      await SharedPreferenceHelper().saveUserPic(newImageUrl!);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile updated successfully')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update profile')),
      );
    }

    setState(() {
      _isUploading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Profile'),
        backgroundColor: Color(0xFF2f30fe),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: _imageFile != null
                        ? FileImage(_imageFile!)
                        : (_imageUrl != null && _imageUrl!.isNotEmpty
                            ? CachedNetworkImageProvider(_imageUrl!)
                            : AssetImage('assets/images/profile.jpg')) as ImageProvider,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Color(0xfffcfcff),
                        shape: BoxShape.circle,
                      ),
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.camera_alt,
                        size: 24,
                        color: Colors.white,
                      ),

                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isUploading ? null : _updateProfile,
              child: _isUploading ? CircularProgressIndicator() : Text('Update Profile',style: TextStyle(color: Colors.white),),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF2f30fe),
                padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }
}
