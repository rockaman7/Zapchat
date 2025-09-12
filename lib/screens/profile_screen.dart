// import 'dart:developer';
import 'dart:developer';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_core/firebase_core.dart'; 
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zapchat/api/apis.dart';
import 'package:zapchat/api/cloudinary_service.dart';
import 'package:zapchat/helper/dialogs.dart';
import 'package:zapchat/main.dart';
import 'package:zapchat/models/chat_user.dart';
import 'package:zapchat/screens/auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final ChatUser user;

  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _image;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: FocusScope.of(context).unfocus,
      child: Scaffold(
        appBar: AppBar(title: const Text('Profile Screen')),

        //floating button to add new user/log out
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: FloatingActionButton.extended(
            backgroundColor: Colors.redAccent,
            onPressed: () async {
              Dialogs.showProgressBar(context);

              await APIs.updateActiveStatus(false);

              //sign out from app
              await APIs.auth.signOut().then((value) async {
                await GoogleSignIn().signOut().then((value) {
                  //for hiding process dialog
                  Navigator.pop(context);
                  //for moving to home screen
                  Navigator.pop(context);

                  APIs.auth=FirebaseAuth.instance;

                  //replacing home screen with login screen
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => LoginScreen()),
                  );
                });
              });
            },
            icon: const Icon(Icons.logout_outlined, color: Colors.white),
            label: Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ),

        // body:
        body: Form(
          key: _formKey,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: mq.width * 0.05),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(
                    //for adding some space
                    width: mq.width,
                    height: mq.height * .03,
                  ),
                  //user profile picture
                  Stack(
                    children: [
                      _image != null
                          ? ClipRRect(
                              //add pp
                              borderRadius: BorderRadius.circular(
                                mq.height * .1,
                              ),
                              child: Image.file(
                                File(
                                  _image!,
                                ), // locally picked image (not yet uploaded)
                                width: mq.height * .2,
                                height: mq.height * .2,
                                fit: BoxFit.cover,
                              ),
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(
                                mq.height * 0.1,
                              ),
                              child: CachedNetworkImage(
                                width: mq.height * 0.2,
                                height: mq.height * 0.2,
                                fit: BoxFit.cover,
                                // imageUrl: widget.user.image ?? "",
                                imageUrl: widget.user.image,
                                placeholder: (context, url) =>
                                    const CircleAvatar(
                                      child: Icon(CupertinoIcons.person),
                                    ),
                                errorWidget: (context, url, error) =>
                                    const CircleAvatar(
                                      child: Icon(CupertinoIcons.person),
                                    ),
                              ),
                            ),
                      //update profile picture button
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: MaterialButton(
                          elevation: 2,
                          onPressed: () {
                            _showBottomSheet(); // pick image from gallery/camera
                          },
                          shape: const CircleBorder(),
                          color: Colors.white,
                          child: Icon(Icons.edit, color: Colors.blueAccent),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: mq.height * .04),

                  //user email label
                  Text(
                    widget.user.email,
                    style: const TextStyle(color: Colors.black87, fontSize: 16),
                  ),

                  SizedBox(height: mq.height * .05),

                  //name input field
                  TextFormField(
                    initialValue: widget.user.name,
                    onSaved: (val) => APIs.me.name = val ?? '',
                    validator: (val) =>
                        val != null && val.isNotEmpty ? null : 'Required Field',
                    decoration: InputDecoration(
                      prefixIcon: const Icon(
                        Icons.person_rounded,
                        color: Colors.blueAccent,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      hintText: 'eg. Bhupinder Jogi',
                      label: Text('Name'),
                    ),
                  ),

                  SizedBox(height: mq.height * .025),

                  //about input field
                  TextFormField(
                    initialValue: widget.user.about,
                    onSaved: (val) => APIs.me.about = val ?? '',
                    validator: (val) =>
                        val != null && val.isNotEmpty ? null : 'Required Field',
                    decoration: InputDecoration(
                      prefixIcon: const Icon(
                        Icons.info_sharp,
                        color: Colors.blueAccent,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      hintText: 'eg. Feeling Happy',
                      label: Text('About'),
                    ),
                  ),

                  SizedBox(height: mq.height * .05),

                  //update profile button
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      shape: StadiumBorder(),
                      minimumSize: Size(mq.width * 0.5, mq.height * 0.06),
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        APIs.updateUserInfo().then((value) {
                          Dialogs.showSnackBar(
                            context,
                            'Profile updated successfully',
                          );
                        });
                      }
                    },
                    icon: Icon(Icons.edit_sharp, size: 24),
                    label: const Text('UPDATE', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  //bottom sheet for picking a profile picture for user
  void _showBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (sheetContext) {
        return ListView(
          shrinkWrap: true,
          padding: EdgeInsets.only(
            top: mq.height * 0.03,
            bottom: mq.height * 0.08,
          ),
          children: [
            const Text(
              'Pick Profile Picture',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            ),

            SizedBox(height: mq.height * .02),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                //pick from gallery
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: const CircleBorder(),
                    fixedSize: Size(mq.width * 0.3, mq.height * .15),
                  ),
                  onPressed: () async {
                    final ImagePicker picker = ImagePicker();

                    // Pick an image
                    final XFile? image = await picker.pickImage(
                      source: ImageSource.gallery,
                    );

                    if (image != null) {
                      log('Image Path: ${image.path}');

                      // Convert to File
                      final File imgFile = File(image.path);

                      // ✅ Check file size
                      final fileSize = await imgFile.length();
                      final sizeInMB = fileSize / (1024 * 1024);

                      if (sizeInMB > 5) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Image too large! Max 5MB allowed."),
                          ),
                        );
                        return; // stop here if file too large
                      }

                      // ✅ Upload to Cloudinary
                      final String? imageUrl =
                          await CloudinaryService.uploadImage(
                            imgFile,
                            "profile_pictures",
                          );

                      if (imageUrl != null) {
                        // ✅ Update Firestore with Cloudinary URL
                        await APIs.updateProfilePicture(imageUrl);

                        // Update local state for instant UI refresh
                        setState(() {
                          _image = image.path; // still use local preview
                        });

                        // Close bottom sheet
                        Navigator.pop(sheetContext);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Image upload failed, try again."),
                          ),
                        );
                      }
                    }
                  },

                  // onPressed: () async {
                  //   final ImagePicker picker = ImagePicker();

                  //   // Pick an image
                  //   final XFile? image = await picker.pickImage(
                  //     source: ImageSource.gallery,
                  //   );
                  //   // if (image != null) {
                  //   //   log('Image Path: ${image.path}');
                  //   //   setState(() {
                  //   //     _image = image.path;
                  //   //   });

                  //   //   // for hiding bottom sheet
                  //   //   if (mounted) Navigator.pop(context);
                  //   // }
                  //   if (image != null) {
                  //     // Convert XFile to File
                  //     File file = File(image.path);

                  //     // Directly call updateProfilePicture with File
                  //     await APIs.updateProfilePicture(file);

                  //     // Hide bottom sheet
                  //     if (mounted) Navigator.pop(context);
                  //   }
                  // },
                  child: Image.asset('images/add_image.png'),
                ),
                //take picture from camera button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: const CircleBorder(),
                    fixedSize: Size(mq.width * 0.3, mq.height * .15),
                  ),
                  onPressed: () async {
                    final ImagePicker picker = ImagePicker();

                    // Pick an image
                    final XFile? image = await picker.pickImage(
                      source: ImageSource.camera,
                    );

                    if (image != null) {
                      log('Image Path: ${image.path}');

                      // Convert to File
                      final File imgFile = File(image.path);

                      // ✅ Check file size
                      final fileSize = await imgFile.length();
                      final sizeInMB = fileSize / (1024 * 1024);

                      if (sizeInMB > 5) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Image too large! Max 5MB allowed."),
                          ),
                        );
                        return; // stop here if file too large
                      }

                      // ✅ Upload to Cloudinary
                      final String? imageUrl =
                          await CloudinaryService.uploadImage(
                            imgFile,
                            "profile_pictures",
                          );

                      if (imageUrl != null) {
                        // ✅ Update Firestore with Cloudinary URL
                        await APIs.updateProfilePicture(imageUrl);

                        // Update local state for instant UI refresh
                        setState(() {
                          _image = image.path; // still use local preview
                        });

                        // Close bottom sheet
                        Navigator.pop(sheetContext);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Image upload failed, try again."),
                          ),
                        );
                      }
                    }
                  },

                  // onPressed: () async {
                  //   final ImagePicker picker = ImagePicker();

                  //   // Pick an image
                  //   final XFile? image = await picker.pickImage(
                  //     source: ImageSource.camera,
                  //   );
                  //   // if (image != null) {
                  //   //   log('Image Path: ${image.path}');
                  //   //   setState(() {
                  //   //     _image = image.path;
                  //   //   });
                  //   //   // for hiding bottom sheet
                  //   //   if (mounted) Navigator.pop(context);
                  //   // }
                  //   if (image != null) {
                  //     // Convert XFile to File
                  //     File file = File(image.path);

                  //     // Directly call updateProfilePicture with File
                  //     await APIs.updateProfilePicture(file);

                  //     // Hide bottom sheet
                  //     if (mounted) Navigator.pop(context);
                  //   }
                  // },
                  child: Image.asset('images/camera.png'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
