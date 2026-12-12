import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../models/study_place.dart';
import 'auth_repository.dart';
import 'firestore_errors.dart';

/// Favourite places at `users/{uid}/favourites/{placeId}`.
/// Firestore's offline cache keeps saved places readable without internet.
class FavouritesRepository {
  FavouritesRepository(this._authRepository, {FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final AuthRepository _authRepository;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _favourites() => _firestore
      .collection('users')
      .doc(_authRepository.requireUid)
      .collection('favourites');

  Future<List<StudyPlace>> fetchFavourites() async {
    try {
      final query = await _favourites()
          .orderBy('savedAt', descending: true)
          .get()
          .timeout(AppConstants.networkTimeout);
      return query.docs.map((doc) => StudyPlace.fromMap(doc.data())).toList();
    } catch (e) {
      throw toAppException(e);
    }
  }

  Future<bool> isFavourite(String placeId) async {
    try {
      final doc = await _favourites()
          .doc(placeId)
          .get()
          .timeout(AppConstants.networkTimeout);
      return doc.exists;
    } catch (e) {
      throw toAppException(e);
    }
  }

  Future<void> addFavourite(StudyPlace place) async {
    try {
      await _favourites()
          .doc(place.id)
          .set(<String, dynamic>{
            ...place.toMap(),
            'savedAt': FieldValue.serverTimestamp(),
          })
          .timeout(AppConstants.networkTimeout);
    } catch (e) {
      throw toAppException(e);
    }
  }

  Future<void> removeFavourite(String placeId) async {
    try {
      await _favourites()
          .doc(placeId)
          .delete()
          .timeout(AppConstants.networkTimeout);
    } catch (e) {
      throw toAppException(e);
    }
  }
}
