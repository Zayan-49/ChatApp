import 'package:shared_preferences/shared_preferences.dart';
class  SharedPreferenceHelper{

  static String userIdKey='USERIDKEY';
  static String userNameKey='USERNAMEKEY';
  static String userEmailKey='USEREMAILKEY';
  static String userPicKey='USERPICKEY';
  static String userDisplayName='USERDISPLAYNAME';


  Future<bool> saveUserId(String id) async {
    SharedPreferences preferences=await SharedPreferences.getInstance();
    return preferences.setString(userIdKey, id);
  }

  Future<bool> saveUserName(String name) async {
    SharedPreferences preferences=await SharedPreferences.getInstance();
    return preferences.setString(userNameKey, name);
  }

  Future<bool> saveUserEmail(String email) async {
    SharedPreferences preferences=await SharedPreferences.getInstance();
    return preferences.setString(userEmailKey, email);
  }

  Future<bool> saveUserPic(String Pic) async {
    SharedPreferences preferences=await SharedPreferences.getInstance();
    return preferences.setString(userPicKey, Pic);
  }

  Future<bool> saveUserDisplayNAme(String displayNAme) async {
    SharedPreferences preferences=await SharedPreferences.getInstance();
    return preferences.setString(userDisplayName, displayNAme);
  }

  Future<String?> getUserId() async {
    SharedPreferences preferences=await SharedPreferences.getInstance();
    return preferences.getString(userIdKey);
  }

  Future<String?> getUserName() async {
    SharedPreferences preferences=await SharedPreferences.getInstance();
    return preferences.getString(userNameKey);
  }

  Future<String?> getUserEmail() async {
    SharedPreferences preferences=await SharedPreferences.getInstance();
    return preferences.getString(userEmailKey);
  }

  Future<String?> getUserPic() async {
    SharedPreferences preferences=await SharedPreferences.getInstance();
    return preferences.getString(userPicKey);
  }

  Future<String?> getUserPDisplayName() async {
    SharedPreferences preferences=await SharedPreferences.getInstance();
    return preferences.getString(userDisplayName);
  }

  // Clear all cached user data on logout
  Future<bool> clearAllUserData() async {
    SharedPreferences preferences=await SharedPreferences.getInstance();
    return preferences.clear();
  }
}