import 'package:chat_app/Database/DatabaseMethods.dart';
import 'package:chat_app/Screens/HomePAge.dart';
import 'package:chat_app/Screens/Sing-upScreen.dart';
import 'package:chat_app/Services/SharedPrefernces.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class loginScreen extends StatefulWidget {
  @override
  State<loginScreen> createState() => _loginScreenState();
}


class _loginScreenState extends State<loginScreen> {
  // ✅ Moved out of build() to prevent recreation on every rebuild
  final GlobalKey<FormState> _formkey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String password = '', email = '', name = '', pic = '', username = '', id = '';

  @override
  void dispose() {
    // ✅ Properly clean up controllers to prevent memory leaks
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    loginuser() async {

        if (password != null && email != null) {
          try{
          // Clear old cached data first to prevent stale data
          await SharedPreferenceHelper().clearAllUserData();

          await FirebaseAuth.instance.signInWithEmailAndPassword(
              email: email, password: password);

          // Fetch user data from Firestore BEFORE navigation
          QuerySnapshot querySnapshot=await Databasemethods().getUserDetail(email);

          name="${querySnapshot.docs[0]["Name"]}";
          id=querySnapshot.docs[0].id;

          pic="${querySnapshot.docs[0]["pic"]}";
          username="${querySnapshot.docs[0]["username"]}";

          // Save to SharedPreferences BEFORE navigation
          await SharedPreferenceHelper().saveUserPic(pic);
          await SharedPreferenceHelper().saveUserId(id);
          await SharedPreferenceHelper().saveUserName(username);
          await SharedPreferenceHelper().saveUserDisplayNAme(name);
          await SharedPreferenceHelper().saveUserEmail(email);

          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Login Successfully')));

          // Navigate AFTER all data is saved
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Homepage()),
          );



        }

        on FirebaseAuthException catch(e){
            print(e);
        }
      }
    }
    return Scaffold(
      body: SingleChildScrollView(

        child: Container(
          child: Stack(
            children: [
              Container(
                height: MediaQuery.of(context).size.height / 3,
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  color: Color(0xFF2f30fe),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.elliptical(
                      MediaQuery.of(context).size.width,
                      125,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "SignIn",
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Login to your account',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade400,
                      ),
                    ),
                    SizedBox(height: 20,)
                  ],
                ),
              ),
        
              Container(
                margin: EdgeInsetsGeometry.only(
                  top: MediaQuery.of(context).size.height / 4.3,
                  left: 20,
                  right: 20,
                ),
                child: Material(
                  borderRadius: BorderRadius.circular(10),
                  elevation: 4,
                  child: Container(
                    padding: EdgeInsets.only(left: 20, right: 20, top: 30),
                    height: MediaQuery.of(context).size.height / 2,
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Form(
                      key: _formkey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Email",
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 11),
                          TextFormField(
                            validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please Enter E-mail';
                            }
                          },
                            controller: emailController,
                            decoration: InputDecoration(
                              prefixIcon: Icon(
                                Icons.email_outlined,
                                color: Color(0xFF2f30fe),
                                size: 28,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.black54),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.black54),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                          SizedBox(height: 20),
                          Text(
                            "Password",
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 12),
                          TextFormField(
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please Enter Password';
                              }
                            },
                            obscureText: true,
                            controller: passwordController,
                            decoration: InputDecoration(
                              prefixIcon: Icon(
                                Icons.password,
                                color: Color(0xFF2f30fe),
                                size: 28,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.black54),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.black54),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 15),
                                child: Text(
                                  'ForgetPassword?',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20,),
                          GestureDetector(
                            onTap: () {
                              if (_formkey.currentState!.validate()) {
                                email = emailController.text.toUpperCase();
                                password = passwordController.text;
                                loginuser();
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              width: MediaQuery.of(context).size.width,
                              decoration: BoxDecoration(
                                  color: Color(0xFF2f30fe),
                                  borderRadius: BorderRadius.circular(10)),
                              child: Center(
                                child: Text(
                                  'Login',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 10,),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Already have an account?',),
        
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => signUpScreen(),));
                                },
                                  child: Text('  Sign-up!',style: TextStyle(color: Colors.blueAccent,fontWeight: FontWeight.bold),))
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
