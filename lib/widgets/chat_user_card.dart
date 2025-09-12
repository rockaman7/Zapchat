import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:zapchat/api/apis.dart';
import 'package:zapchat/helper/my_date_util.dart';
import 'package:zapchat/main.dart';
import 'package:zapchat/models/chat_user.dart';
import 'package:zapchat/models/message.dart';
import 'package:zapchat/screens/chat_screen.dart';
import 'package:zapchat/widgets/dialogs/profile_dialog.dart';

class ChatUserCard extends StatefulWidget {
  final ChatUser user;
  const ChatUserCard({super.key, required this.user});

  @override
  State<ChatUserCard> createState() => _ChatUserCardState();
}

class _ChatUserCardState extends State<ChatUserCard> {
  @override
  Widget build(BuildContext context) {
    //last message info(if null --> no message)
    Message? _message;

    return Card(
      //ChatUserCard design and layout
      margin: EdgeInsets.symmetric(horizontal: mq.width * .03, vertical: 4.5),
      color: const Color.fromARGB(255, 255, 250, 250),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),

      child: InkWell(
        onTap: () {
          //for navigating on chat screen
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ChatScreen(user: widget.user)),
          );
        },
        child: StreamBuilder(
          stream: APIs.getLastMessage(widget.user),
          builder: (context, snapshot) {
            final data = snapshot.data?.docs;
            final list =
                data?.map((e) => Message.fromJson(e.data())).toList() ?? [];
            if (list.isNotEmpty) _message = list[0];

            return ListTile(
              //user profile picture
              leading: InkWell(
                onTap: (){
                  showDialog(context: context, builder: (_)=> ProfileDialog(user: widget.user));
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(mq.height * .3),
                  child: CachedNetworkImage(
                    width: mq.height * .052,
                    height: mq.height * .052,
                
                    imageUrl: widget.user.image,
                    // placeholder: (context, url) => CircularProgressIndicator(),
                    errorWidget: (context, url, error) =>
                        CircleAvatar(child: Icon(CupertinoIcons.person)),
                  ),
                ),
              ),

              //user name
              title: Text(widget.user.name),

              //last message
              subtitle: Text(
                _message != null
                    ? _message!.type == Type.image
                          ? 'image'
                          : _message!.msg
                    : widget.user.about,
                maxLines: 1,
              ),

              //last message time
              trailing: _message == null
                  ? null //show nothing when message is sent
                  : _message!.read.isEmpty && _message!.fromId != APIs.user.uid
                  ?
                    //show for unread messages
                    Container(
                      width: 15,
                      height: 15,
                      decoration: BoxDecoration(
                        color: Colors.lightGreenAccent.shade400,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    )
                  :
                    // message sent time
                    Text(
                      MyDateUtil.getLastMessageTime(
                        context: context,
                        time: _message!.sent,
                      ),
                      style: const TextStyle(color: Colors.black54),
                    ),
            );
          },
        ),
      ),
    );
  }
}
