import 'package:appointments_projects_app/Auth/presentation/widget/create_account_button.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/date_drop_list.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/email_text_field.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/name_text_field.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/password_text_field.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/phone_text_field.dart';
import 'package:flutter/material.dart';

class GuestLoginScreen extends StatefulWidget {
  const GuestLoginScreen({super.key});

  @override
  State<GuestLoginScreen> createState() => _GuestLoginScreenState();
}

class _GuestLoginScreenState extends State<GuestLoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("guest")),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 50.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Container(
                  // width: 300,
                  // height: 380,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Theme.of(context).colorScheme.surfaceContainer,
                  ),

                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Log-In",
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 24),
                          ),

                          SizedBox(height: 20),
                          Text(
                            "FULL NAME",
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                          ),
                          SizedBox(height: 10),
                          NameTextField(nameController: _nameController),
                          SizedBox(height: 10),
                          Text(
                            "Phone",
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                          ),
                          SizedBox(height: 10,),
                          PhoneTextField(phoneController: _phoneController),
                          SizedBox(height: 10),
                          CreateAccountButton(
                            formKey: _formKey,
                            phone: _phoneController.text,
                            nameController: _nameController,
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
      ),
    );
  }

// MAIN REGISTRATION HANDLER
// Future<void> _handleRegister() async {
//   if (!_formKey.currentState!.validate()) {
//     return;
//   }
//
//   setState(() => _isLoading = true);
//
//   try {
//     // 1. CREATE FIREBASE AUTH USER
//     UserCredential userData = await FirebaseAuth.instance
//         .createUserWithEmailAndPassword(
//       email: _emailController.text.trim(),
//       password: _passwordController.text,
//     );
//
//     // 2. UPLOAD IMAGE IF PROVIDED
//     if (pickedImage != null) {
//       try {
//         imgLink = await uplouadToCloudinary(pickedImage);
//       } catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Image upload failed: $e'),
//             backgroundColor: Theme.of(context).colorScheme.error,
//           ),
//         );
//         // Continue without image
//       }
//     }
//
//     // 3. CREATE USER OBJECT
//     clsUser newUser = clsUser(
//       id: userData.user!.uid,
//       name: _nameController.text.trim(),
//
//       phone: _phoneController.text.trim(),
//       role: "Client",
//       profileImage: imgLink.isNotEmpty ? imgLink : null,
//
//       createdAt: DateTime.now(),
//       birthdate: DateTime.parse(_dateController.text),
//
//     );
//
//     // 4. SAVE TO FIRESTORE
//     bool success = await UserService.addUser(newUser);
//
//     if (!success) {
//       throw Exception('Failed to save user to database');
//     }
//
//     // 5. SEND EMAIL VERIFICATION
//     if (userData.user != null) {
//       await userData.user!.sendEmailVerification();
//     }
//
//     // 6. SHOW SUCCESS MESSAGE
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('Account created! Check email to verify.'),
//         backgroundColor: Colors.green,
//         duration: Duration(seconds: 3),
//       ),
//     );
//
//     // 7. NAVIGATE TO LOGIN
//     Future.delayed(Duration(seconds: 1), () {
//       Navigator.of(context).pushReplacementNamed('/login');
//     });
//
//   } on FirebaseAuthException catch (e) {
//     String errorMessage = 'Registration failed';
//
//     if (e.code == 'weak-password') {
//       errorMessage = 'Password is too weak';
//     } else if (e.code == 'email-already-in-use') {
//       errorMessage = 'Email already registered';
//     } else if (e.code == 'invalid-email') {
//       errorMessage = 'Invalid email format';
//     }
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(errorMessage),
//         backgroundColor: Theme.of(context).colorScheme.error,
//       ),
//     );
//   } catch (e) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('Error: ${e.toString()}'),
//         backgroundColor: Theme.of(context).colorScheme.error,
//       ),
//     );
//     print('Registration error: $e');
//   } finally {
//     setState(() => _isLoading = false);
//   }
// }

// CLOUDINARY UPLOAD
}
