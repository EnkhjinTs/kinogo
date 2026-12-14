import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/movie.dart';

/// Үзсэн киноны түүх Firestore-д: users/{uid}/history/{tmdbId}
class HistoryService {
  HistoryService(this.uid);

  final String uid;

  CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection('users').doc(uid).collection('history');

  Stream<QuerySnapshot<Map<String, dynamic>>> watch() =>
      _collection.orderBy('watchedAt', descending: true).snapshots();

  Future<void> add(Movie movie) {
    return _collection.doc(movie.id).set({
      'tmdbId': movie.tmdbId,
      'title': movie.title,
      'poster': movie.poster,
      'watchedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> remove(String movieId) => _collection.doc(movieId).delete();
}
