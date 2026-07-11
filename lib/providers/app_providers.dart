import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/application_model.dart';
import '../models/opportunity_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

final currentUserProfileProvider = StreamProvider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);

  return authState.when(
    data: (user) {
      if (user == null) {
        return Stream<UserModel?>.empty();
      }

      return ref.read(firestoreServiceProvider).streamUser(user.uid);
    },
    loading: () => Stream<UserModel?>.empty(),
    error: (_, _) => Stream<UserModel?>.empty(),
  );
});

final opportunitiesProvider = StreamProvider<List<OpportunityModel>>((ref) {
  return ref.read(firestoreServiceProvider).streamOpportunities();
});

final studentApplicationsProvider =
    StreamProvider.family<List<ApplicationModel>, String>((ref, studentId) {
      return ref
          .read(firestoreServiceProvider)
          .streamApplicationsForStudent(studentId);
    });
