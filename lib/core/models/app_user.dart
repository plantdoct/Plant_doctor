import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

class AppUser {
  final String uid;
  final String? displayName;
  final String? email;
  final String? photoURL;

  AppUser({
    required this.uid,
    this.displayName,
    this.email,
    this.photoURL,
  });

  factory AppUser.fromFirebaseAuth(firebase_auth.User user) {
    return AppUser(
      uid: user.uid,
      displayName: user.displayName,
      email: user.email,
      photoURL: user.photoURL,
    );
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      uid: json['uid'],
      displayName: json['displayName'],
      email: json['email'],
      photoURL: json['photoURL'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'displayName': displayName,
      'email': email,
      'photoURL': photoURL,
    };
  }

  String toJsonString() {
    return json.encode(toJson());
  }

  factory AppUser.fromJsonString(String jsonString) {
    return AppUser.fromJson(json.decode(jsonString));
  }
}
