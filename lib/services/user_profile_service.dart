import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myapp/models/user_profile.dart';

class UserProfileService {
  final FirebaseFirestore _firestore;

  UserProfileService(this._firestore);

  Stream<UserProfile> userProfileStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => UserProfile.fromJson(doc.data()!));
  }

  Future<void> updateUserProfile(UserProfile userProfile) {
    return _firestore
        .collection('users')
        .doc(userProfile.uid)
        .update(userProfile.toJson());
  }
}
