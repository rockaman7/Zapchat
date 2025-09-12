// class Message {
//   Message({
//     required this.toId,
//     required this.msg,
//     required this.read,
//     required this.type,
//     required this.fromId,
//     required this.sent,
//     String? imgId
//   });
//   late final String toId;
//   late final String msg;
//   late final String read;
//   late final String fromId;
//   late final String sent;
//   late final Type type;
//   String? imgId;
  
//   Message.fromJson(Map<String, dynamic> json){
//     toId = json['told'].toString();
//     msg = json['msg'].toString();
//     read = json['read'].toString();
//     type = json['type'].toString()== Type.image.name? Type.image:Type.text ;
//     fromId = json['fromId'].toString();
//     sent = json['sent'].toString();
//     imgId = json['imgId'];
//   }

//   Map<String, dynamic> toJson() {
//     final data = <String, dynamic>{};
//     data['told'] = toId;
//     data['msg'] = msg;
//     data['read'] = read;
//     data['type'] = type.name;
//     data['fromId'] = fromId;
//     data['sent'] = sent;
//     if (imgId != null) data['imgId'] = imgId;
//     return data;
//   }
// }
class Message {
  final String toId;
  final String msg;
  final String read;
  final Type type;
  final String fromId;
  final String sent;
  final String? imgId; // <-- NEW (nullable)

  Message({
    required this.toId,
    required this.msg,
    required this.read,
    required this.type,
    required this.fromId,
    required this.sent,
    this.imgId, // <-- optional
  });

  Map<String, dynamic> toJson() {
    return {
      'toId': toId,
      'msg': msg,
      'read': read,
      'type': type.name, // store enum as string
      'fromId': fromId,
      'sent': sent,
      'imgId': imgId, // include only if not null
    };
  }

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      toId: json['toId'] ?? '',
      msg: json['msg'] ?? '',
      read: json['read'] ?? '',
      type: Type.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => Type.text,
      ),
      fromId: json['fromId'] ?? '',
      sent: json['sent'] ?? '',
      imgId: json['imgId'], // <-- safe (nullable)
    );
  }
}

enum Type{text,image}