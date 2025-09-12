class ChatUser {
  ChatUser({
    required this.image,
    required this.about,
    required this.name,
    required this.createdAt,
    required this.id,
    required this.lastActive,
    required this.isOnline,
    required this.email,
    required this.pushToken,
    
  });
  late  String image;
  late  String about;
  late  String name;
  late  String createdAt;
  late  String id;
  late  String lastActive;
  late  bool isOnline;
  late  String email;
  late  String pushToken;
  
  //after receiving data coming from json this func is called
  // and it will convert our data into dart object i.e custom object using fromJson
  ChatUser.fromJson(Map<String, dynamic> json){
    image = json['image'] ?? '';
    about = json['about']?? '';
    name = json['name']?? '';
    createdAt = json['created_at']?? '';
    id = json['id']?? '';
    lastActive = json['last_active']?? '';
    isOnline = json['is_online']?? '';
    email = json['email']?? '';
    pushToken = json['push_token']?? '';
  }

  //when we want to send data to us only i.e. to server 
  //and converts the custom object to json using toJson
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['image'] = image;
    data['about'] = about;
    data['name'] = name;
    data['created_at'] = createdAt;
    data['id'] = id;
    data['last_active'] = lastActive;
    data['is_online'] = isOnline;
    data['email'] = email;
    data['push_token'] = pushToken;
    return data;
  }
}