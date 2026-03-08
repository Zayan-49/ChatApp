import 'package:chat_app/Database/DatabaseMethods.dart';
import 'package:chat_app/Screens/HomePAge.dart';
import 'package:chat_app/Services/SharedPrefernces.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:random_string/random_string.dart';

class signUpScreen extends StatefulWidget {
  @override
  State<signUpScreen> createState() => _signUpScreenState();
}

class _signUpScreenState extends State<signUpScreen> {
  final _formkey = GlobalKey<FormState>();
  late TextEditingController emailController;
  late TextEditingController passwordController;
  late TextEditingController confirmPasswordController;
  late TextEditingController nameController;

  String password = '', email = '', name = '', confirmpassword = '';

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    confirmPasswordController = TextEditingController();
    nameController = TextEditingController();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    nameController.dispose();
    super.dispose();
  }

  registration() async {
    if (password != null && password == confirmpassword) {
      try {
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);
        String id = randomAlphaNumeric(10);
        String user = emailController.text.replaceFirst('@gmail.com', '');
        String updatedUsername =
            user.replaceFirst(user[0], user[0].toUpperCase());
        String firstLatter = user.substring(0, 1).toUpperCase();

        Map<String, dynamic> userDetails = {
          'Name': nameController.text,
          'Email': emailController.text,
          'username': updatedUsername.toUpperCase(),
          'pic': "",
          'id': id,
          'Key': firstLatter
        };

        Databasemethods().addUserDetail(userDetails, id);
        await SharedPreferenceHelper().saveUserDisplayNAme(nameController.text);
        await SharedPreferenceHelper().saveUserEmail(emailController.text);
        await SharedPreferenceHelper().saveUserName(
          emailController.text.replaceAll('@gmail.com', '').toUpperCase(),
        );
        await SharedPreferenceHelper().saveUserId(id);
        await SharedPreferenceHelper().saveUserPic('');

        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Registered Successfully')));
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Homepage()),
        );
      } on FirebaseAuthException catch (e) {
        print(e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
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
                    "SignUp",
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Create a new account',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade400,
                    ),
                  ),
                  SizedBox(height: 60),
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.only(
                top: MediaQuery.of(context).size.height / 5.3,
                left: 20,
                right: 20,
              ),
              child: Material(
                borderRadius: BorderRadius.circular(10),
                elevation: 4,
                child: Container(
                  padding: EdgeInsets.only(left: 20, right: 20, top: 30, bottom: 20),
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Form(
                    key: _formkey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Name",
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 11),
                        TextFormField(
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please Enter Name';
                            }
                          },
                          controller: nameController,
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Icons.person_outline_outlined,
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
                        SizedBox(height: 20),
                        Text(
                          "Confirm Password",
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 12),
                        TextFormField(
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Password miss match';
                            }
                          },
                          obscureText: true,
                          controller: confirmPasswordController,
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
                        SizedBox(height: 30),
                        GestureDetector(
                          onTap: () {
                            if (_formkey.currentState!.validate()) {
                              setState(() {
                                name = nameController.text;
                                email = emailController.text;
                                password = passwordController.text;
                                confirmpassword =
                                    confirmPasswordController.text;
                              });
                              registration();
                            }
                          },
                          child: Container(
                            height: 60,
                            padding: EdgeInsets.symmetric(vertical: 10),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Color(0xFF2f30fe),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                'Sign-up',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),

                      ],
                    ),
                  ),
                ),

              ),
            ),
          ],
        ),
      ),
    );
  }
}
// import 'package:chat_app/Database/DatabaseMethods.dart';
// import 'package:chat_app/Screens/HomePAge.dart';
// import 'package:chat_app/Services/SharedPrefernces.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:random_string/random_string.dart';
//
//
// class signUpScreen extends StatefulWidget {
//   @override
//   State<signUpScreen> createState() => _signUpScreenState();
// }
//
// class _signUpScreenState extends State<signUpScreen> {
//   @override
//   Widget build(BuildContext context) {
//     final _formkey = GlobalKey<FormState>();
//     TextEditingController emailController = TextEditingController();
//     TextEditingController passwordController = TextEditingController();
//     TextEditingController confirmPasswordController = TextEditingController();
//     TextEditingController nameController = TextEditingController();
//     String password = '', email = '', name = '', confirmpassword = '';
//     registration() async {
//       if (password != null && password == confirmpassword) {
//         try {
//           UserCredential userCredential = await FirebaseAuth.instance
//               .createUserWithEmailAndPassword(email: email, password: password);
//           String id = randomAlphaNumeric(10);
//           String user=emailController.text.replaceFirst('@gmail.com', '');
//           String updatedUsername=user.replaceFirst(user[0], user[0].toUpperCase());
//           String firstLatter=user.substring(0,1).toUpperCase();
//
//           Map<String, dynamic> userDetails = {
//             'Name': nameController.text,
//             'Email': emailController.text,
//             'username':updatedUsername.toUpperCase() ,
//             'pic': "",
//             'id': id,
//             'Key':firstLatter
//           };
//
//           Databasemethods().addUserDetail(userDetails, id);
//           await SharedPreferenceHelper().saveUserDisplayNAme(
//             nameController.text,
//           );
//           await SharedPreferenceHelper().saveUserEmail(emailController.text);
//           await SharedPreferenceHelper().saveUserName(
//             emailController.text.replaceAll('@gmail.com', '').toUpperCase(),
//           );
//           await SharedPreferenceHelper().saveUserId(id);
//           await SharedPreferenceHelper().saveUserPic('');
//
//           ScaffoldMessenger.of(
//             context,
//           ).showSnackBar(SnackBar(content: Text('Registered Successfully')));
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => Homepage()),
//           );
//         } on FirebaseAuthException catch (e) {
//           print(e);
//         }
//       }
//     }
//
//     return Scaffold(
//       body: Container(
//         child: Stack(
//           children: [
//             Container(
//               height: MediaQuery.of(context).size.height / 3,
//               width: MediaQuery.of(context).size.width,
//               decoration: BoxDecoration(
//                 color: Color(0xFF2f30fe),
//                 borderRadius: BorderRadius.vertical(
//                   bottom: Radius.elliptical(
//                     MediaQuery.of(context).size.width,
//                     125,
//                   ),
//                 ),
//               ),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(
//                     "SignUp",
//                     style: TextStyle(
//                       fontSize: 30,
//
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                   Text(
//                     'Create a new account',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w500,
//                       color: Colors.grey.shade400,
//                     ),
//                   ),
//                   SizedBox(height: 60),
//                 ],
//               ),
//             ),
//
//             Container(
//               margin: EdgeInsetsGeometry.only(
//                 top: MediaQuery.of(context).size.height / 5.3,
//                 left: 20,
//                 right: 20,
//               ),
//               child: Material(
//                 borderRadius: BorderRadius.circular(10),
//                 elevation: 4,
//                 child: Container(
//                   padding: EdgeInsets.only(left: 20, right: 20, top: 30),
//                   height: MediaQuery.of(context).size.height / 1.5,
//                   width: MediaQuery.of(context).size.width,
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Form(
//                     key: _formkey,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           "Name",
//                           style: TextStyle(
//                             fontSize: 23,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         SizedBox(height: 11),
//                         TextFormField(
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Please Enter Name';
//                             }
//                           },
//                           controller: nameController,
//                           decoration: InputDecoration(
//                             prefixIcon: Icon(
//                               Icons.person_outline_outlined,
//                               color: Color(0xFF2f30fe),
//                               size: 28,
//                             ),
//                             enabledBorder: OutlineInputBorder(
//                               borderSide: BorderSide(color: Colors.black54),
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                             focusedBorder: OutlineInputBorder(
//                               borderSide: BorderSide(color: Colors.black54),
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 20),
//                         Text(
//                           "Email",
//                           style: TextStyle(
//                             fontSize: 23,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         SizedBox(height: 11),
//                         TextFormField(
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Please Enter E-mail';
//                             }
//                           },
//                           controller: emailController,
//                           decoration: InputDecoration(
//                             prefixIcon: Icon(
//                               Icons.email_outlined,
//                               color: Color(0xFF2f30fe),
//                               size: 28,
//                             ),
//                             enabledBorder: OutlineInputBorder(
//                               borderSide: BorderSide(color: Colors.black54),
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                             focusedBorder: OutlineInputBorder(
//                               borderSide: BorderSide(color: Colors.black54),
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 20),
//                         Text(
//                           "Password",
//                           style: TextStyle(
//                             fontSize: 23,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         SizedBox(height: 12),
//                         TextFormField(
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Please Enter Password';
//                             }
//                           },
//                           obscureText: true,
//                           controller: passwordController,
//                           decoration: InputDecoration(
//                             prefixIcon: Icon(
//                               Icons.password,
//                               color: Color(0xFF2f30fe),
//
//                               size: 28,
//                             ),
//                             enabledBorder: OutlineInputBorder(
//                               borderSide: BorderSide(color: Colors.black54),
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                             focusedBorder: OutlineInputBorder(
//                               borderSide: BorderSide(color: Colors.black54),
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 20),
//                         Text(
//                           "Confirm Password",
//                           style: TextStyle(
//
//
//                             fontSize: 23,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         SizedBox(height: 12),
//                         TextFormField(
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Password miss match';
//                             }
//                           },
//                           obscureText: true,
//                           controller: confirmPasswordController,
//                           decoration: InputDecoration(
//                             prefixIcon: Icon(
//                               Icons.password,
//                               color: Color(0xFF2f30fe),
//                               size: 28,
//                             ),
//                             enabledBorder: OutlineInputBorder(
//                               borderSide: BorderSide(color: Colors.black54),
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                             focusedBorder: OutlineInputBorder(
//                               borderSide: BorderSide(color: Colors.black54),
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 20),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//                GestureDetector(
//                 onTap: () {
//                   if (_formkey.currentState!.validate()) {
//                     setState(() {
//                       name = nameController.text;
//                       email = emailController.text;
//                       password = passwordController.text;
//                       confirmpassword = confirmPasswordController.text;
//                     });
//                     registration();
//                   }
//                 },
//                 child: Container(
//                   margin: EdgeInsets.only(
//                     top: MediaQuery.of(context).size.height / 1.15,
//                     right: 20,
//                     left: 20,
//                   ),
//                   height: 60,
//                   padding: EdgeInsets.symmetric(vertical: 10),
//                   width: MediaQuery.of(context).size.width,
//                   decoration: BoxDecoration(
//                     color: Color(0xFF2f30fe),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Center(
//                     child: Text(
//                       'Sign-up',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 22,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
