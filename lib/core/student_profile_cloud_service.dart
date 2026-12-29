import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StudentProfileCloudService {
  static DocumentReference<Map<String, dynamic>> _documentForUid(String uid) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('profile')
        .doc('main');
  }

  static Future<Map<String, dynamic>?> load() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    final document = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('profile')
        .doc('main');
    final snapshot = await document.get();
    // Ne jamais retourner à l'interface le profil d'une session terminée.
    if (FirebaseAuth.instance.currentUser?.uid != uid) return null;
    return snapshot.exists ? snapshot.data() : null;
  }

  static Future<void> savePhoto(String photoBase64) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final document = _documentForUid(uid);
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    await document.set({
      'photoBase64': photoBase64,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> deletePhoto() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final document = _documentForUid(uid);
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    await document.set({
      'photoBase64': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> saveName(String name) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final document = _documentForUid(uid);
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    await document.set({
      'name': name.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> save({
    required String level,
    required String track,
    required String series,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final document = _documentForUid(uid);
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    await document.set({
      'level': level,
      'track': track,
      'series': series,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
