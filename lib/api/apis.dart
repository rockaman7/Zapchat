import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';

import 'notification_access_token.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart';
import 'package:zapchat/api/cloudinary_service.dart';
// import 'package:zapchat/api/notification_access_token.dart';
import 'package:zapchat/models/chat_user.dart';
import 'package:zapchat/models/message.dart';
// import 'cloudinary_service.dart';

class APIs {
  // for authentication
  static FirebaseAuth auth = FirebaseAuth.instance;

  //for accessing cloud firestore database
  static FirebaseFirestore firestore = FirebaseFirestore.instance;

  //for storing self information
  static late ChatUser me;

  //to return current user
  static User get user => auth.currentUser!;

  // for accessing firebase messaging (Push Notification)
  static FirebaseMessaging fMessaging = FirebaseMessaging.instance;

  // for getting firebase messaging token
  static Future<void> getFirebaseMessagingToken() async {
    await fMessaging.requestPermission();

    await fMessaging.getToken().then((t) {
      if (t != null) {
        me.pushToken = t;
        log('Push Token: $t');
      }
    });
  }

  // for sending push notification (using new FCM v1 API)
  static Future<void> sendPushNotification(
    ChatUser chatUser,
    String msg,
  ) async {
    try {
      final body = {
        "message": {
          "token": chatUser.pushToken,
          "notification": {
            "title": me.name, // our name should be sent
            "body": msg,
          },
        },
      };

      // Firebase Project > Project Settings > General Tab > Project ID
      const projectID = 'zapchat-01'; // <-- replace with YOUR project ID

      // get firebase admin token from our helper class
      final bearerToken = await NotificationAccessToken.getToken;

      log('bearerToken: $bearerToken');

      // handle null token
      if (bearerToken == null) return;

      var res = await post(
        Uri.parse(
          'https://fcm.googleapis.com/v1/projects/zapchat-01/messages:send',
        ),

        headers: {
          HttpHeaders.contentTypeHeader: 'application/json',
          HttpHeaders.authorizationHeader: 'Bearer $bearerToken',
        },
        body: jsonEncode(body),
      );

      log('Response status: ${res.statusCode}');
      log('Response body: ${res.body}');
    } catch (e) {
      log('\nsendPushNotificationE: $e');
    }
  }

  //for checking if user exist or not ?
  static Future<bool> userExists() async {
    return (await firestore.collection('users').doc(user.uid).get()).exists;
  }

  // for adding an chat user for our conversation
  static Future<bool> addChatUser(String email) async {
    final data = await firestore
        .collection('users')
        .where('email', isEqualTo: email)
        .get();

    log('data: ${data.docs}');

    if (data.docs.isNotEmpty && data.docs.first.id != user.uid) {
      //user exists
      log('user exists: ${data.docs.first.data()}');

      firestore
          .collection('users')
          .doc(user.uid)
          .collection('my_users')
          .doc(data.docs.first.id)
          .set({});

      return true;
    } else {
      //user doesn't exists

      return false;
    }
  }

  //for getting current user info
  static Future<void> getSelfInfo() async {
    await firestore.collection('users').doc(user.uid).get().then((user) async {
      if (user.exists) {
        me = ChatUser.fromJson(user.data()!);
        log('My Data: ${user.data()}');
      } else {
        await CreateUser().then((value) => getSelfInfo());
      }
    });
  }

  //for creating a new user
  static Future<void> CreateUser() async {
    final time = DateTime.now().millisecondsSinceEpoch.toString();

    final chatUser = ChatUser(
      id: user.uid,
      name: user.displayName.toString(),
      email: user.email.toString(),
      about: "Hey,I'm using Zap chat!",
      image: user.photoURL.toString(),
      createdAt: time,
      isOnline: false,
      lastActive: time,
      pushToken: '',
    );
    return await firestore
        .collection('users')
        .doc(user.uid)
        .set(chatUser.toJson());
  }

  // for getting id's of known users from firestore database
  static Stream<QuerySnapshot<Map<String, dynamic>>> getMyUsersId() {
    return firestore
        .collection('users')
        .doc(user.uid)
        .collection('my_users')
        .snapshots();
  }

  // for getting all users from firestore database
  static Stream<QuerySnapshot<Map<String, dynamic>>> getAllUsers(
    List<String> userIds,
  ) {
    log('\nUserIds: $userIds');

    return firestore
        .collection('users')
        .where(
          'id',
          whereIn: userIds.isEmpty ? [''] : userIds,
        ) //because empty list throws an error
        // .where('id', isNotEqualTo: user.uid)
        .snapshots();
  }

  // for adding an user to my user when first message is send
  static Future<void> sendFirstMessage(
    ChatUser chatUser,
    String msg,
    Type type, {
    String? imgId, // optional
  }) async {
    await firestore
        .collection('users')
        .doc(chatUser.id)
        .collection('my_users')
        .doc(user.uid)
        .set({})
        .then((value) => sendMessage(chatUser, msg, type, imgId: imgId));
  }

  //for updating user info
  static Future<void> updateUserInfo() async {
    return await firestore.collection('users').doc(user.uid).update({
      'name': me.name,
      'about': me.about,
    });
  }

  // update profile picture of user
  static Future<void> updateProfilePicture(String imageUrl) async {
    try {
      // Save the returned image URL in Firestore & local user object
      me.image = imageUrl;
      await firestore.collection('users').doc(user.uid).update({
        'image': me.image,
      });
    } catch (e) {
      log("Error updating profile picture: $e");
    }
  }

  // update profile picture of user dummy
  // static Future<void> updateProfilePicture(File file) async {
  //   try {
  //     // Upload image to Cloudinary (unsigned)
  //     final url = await CloudinaryService.uploadImage(file);
  //     if (url != null) {
  //       // Save the returned image URL in Firestore & local user object
  //       me.image = url;
  //       await firestore.collection('users').doc(user.uid).update({
  //         'image': me.image,
  //       });
  //     } else {
  //       throw Exception("Image upload failed");
  //     }
  //   } catch (e) {
  //     print("Error updating profile picture: $e");
  //   }
  // }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getUserInfo(
    ChatUser chatUser,
  ) {
    return firestore
        .collection('users')
        .where('id', isEqualTo: chatUser.id)
        .snapshots();
  }

  //update online or last active status of user
  static Future<void> updateActiveStatus(bool isOnline) async {
    firestore.collection('users').doc(user.uid).update({
      'is_online': isOnline,
      'last_active': DateTime.now().millisecondsSinceEpoch.toString(),
      'push_token': me.pushToken,
    });
  }

  /*~~~~~~~~~~~~~~~~~~~~~~~~~~~~Chat screen related APIs~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ */
  //chats (collection) -- > conversation_id (doc) -- > messages (collection) -- > message (doc)

  //used for getting conversation id
  static String getConversationID(String id) => user.uid.hashCode <= id.hashCode
      ? '${user.uid}_$id'
      : '${id}_${user.uid}';

  //for getting all message of a specific conversation from firestore database
  static Stream<QuerySnapshot<Map<String, dynamic>>> getAllMessages(
    ChatUser user,
  ) {
    return firestore
        .collection('chats/${getConversationID(user.id)}/messages/')
        // .where('id', isNotEqualTo: user.uid)
        .orderBy('sent', descending: true)
        .snapshots();
  }

  // //for sending messages
  // static Future<void> sendMessage(
  //   ChatUser chatUser,
  //   String msg,
  //   Type type,
  // ) async {
  //   //message sending time(also used as id)
  //   final time = DateTime.now().millisecondsSinceEpoch.toString();

  //   //message to send
  //   final Message message = Message(
  //     toId: chatUser.id,
  //     msg: msg,
  //     read: '',
  //     type: type,
  //     fromId: user.uid,
  //     sent: time,
  //   );
  //   final ref = firestore.collection(
  //     'chats/${getConversationID(chatUser.id)}/messages/',
  //   );
  //   await ref
  //       .doc(time)
  //       .set(message.toJson())
  //       .then(
  //         (value) =>
  //             sendPushNotification(chatUser, type == Type.text ? msg : 'image'),
  //       );
  // }

  // --- REPLACE your existing sendMessage with this ---
  static Future<void> sendMessage(
    ChatUser chatUser,
    String msg,
    Type type, {
    String? imgId, // <-- optional named parameter
  }) async {
    final time = DateTime.now().millisecondsSinceEpoch.toString();

    final Message message = Message(
      toId: chatUser.id, // ensure this matches your Message model field name
      msg: msg,
      read: '',
      type: type,
      fromId: user.uid,
      sent: time,
      imgId: imgId, // pass imgId into the model (nullable)
    );

    final ref = firestore.collection(
      'chats/${getConversationID(chatUser.id)}/messages/',
    );

    await ref
        .doc(time)
        .set(message.toJson())
        .then(
          (value) => sendPushNotification(
            chatUser,
            type == Type.text ? msg : '📷 image',
          ),
        );
  }

  //update read status of messages
  static Future<void> updateMessageReadStatus(Message message) async {
    firestore
        .collection('chats/${getConversationID(message.fromId)}/messages/')
        .doc(message.sent)
        .update({'read': DateTime.now().millisecondsSinceEpoch.toString()});
  }

  //get only last message of specific chat
  static Stream<QuerySnapshot<Map<String, dynamic>>> getLastMessage(
    ChatUser user,
  ) {
    return firestore
        .collection('chats/${getConversationID(user.id)}/messages/')
        .orderBy('sent', descending: true)
        .limit(1)
        .snapshots();
  }

  //send chat image
  static Future<void> sendChatImage(ChatUser chatUser, File file) async {
    try {
      final imageUrl = await CloudinaryService.uploadImage(
        file,
        "chat_images/${getConversationID(chatUser.id)}",
      );

      if (imageUrl != null) {
        final publicId = CloudinaryService.extractPublicIdFromUrl(imageUrl);

        final userDoc = await firestore
            .collection('users')
            .doc(user.uid)
            .collection('my_users')
            .doc(chatUser.id)
            .get();

        if (userDoc.exists) {
          await sendMessage(chatUser, imageUrl, Type.image, imgId: publicId);
        } else {
          await sendFirstMessage(
            chatUser,
            imageUrl,
            Type.image,
            imgId: publicId,
          );
        }
      }
    } catch (e) {
      log("Error sending chat image: $e");
    }
  }

  // // send chat image
  // static Future<void> sendChatImage(ChatUser chatUser, File file) async {
  //   try {
  //     // 1. Upload image to Cloudinary
  //     final imageUrl = await CloudinaryService.uploadImage(
  //       file,
  //       "chat_images/${getConversationID(chatUser.id)}",
  //     );

  //     if (imageUrl != null) {
  //       // 2. Extract Cloudinary public_id
  //       final publicId = CloudinaryService.extractPublicIdFromUrl(imageUrl);

  //       // 3. Send message with url + imgId
  //       await sendMessage(chatUser, imageUrl, Type.image, imgId: publicId);
  //     }
  //   } catch (e) {
  //     log("Error sending chat image: $e");
  //   }
  // }

  // delete message
  static Future<void> deleteMessage(Message message) async {
    try {
      await firestore
          .collection('chats/${getConversationID(message.toId)}/messages/')
          .doc(message.sent)
          .delete();

      if (message.type == Type.image && message.imgId != null) {
        final success = await CloudinaryService.deleteImageByPublicId(
          message.imgId!,
        );
        if (!success) {
          log("⚠️ Failed to delete Cloudinary image: ${message.imgId}");
        }
      }
    } catch (e) {
      log("Error deleting message: $e");
    }
  }

  // update message
  static Future<void> updateMessage(Message message, String updatedMsg) async {
    try {
      await firestore
          .collection('chats/${getConversationID(message.toId)}/messages/')
          .doc(message.sent)
          .update({'msg': updatedMsg});
    } catch (e) {
      log("Error updating message: $e");
    }
  }
}
