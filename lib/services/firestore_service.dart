import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/application_model.dart';
import '../models/opportunity_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> saveUser({
    required String uid,
    required String name,
    required String email,
    required String role,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
      'skills': [],
      'photo': '',
      'bio': '',
      'companyName': '',
      'isOnboarded': false,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Stream<UserModel?> streamUser(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return UserModel.fromMap(snapshot.data() ?? {});
    });
  }

  Future<void> updateUserProfile({
    required String uid,
    required Map<String, dynamic> updates,
  }) async {
    await _firestore.collection('users').doc(uid).update(updates);
  }

  Future<void> createOpportunity({
    required String title,
    required String company,
    required String location,
    required String description,
    required String category,
    required String duration,
    required String? compensation,
    required List<String> skills,
    required String postedBy,
    required String postedByName,
  }) async {
    await _firestore.collection('opportunities').add({
      'title': title,
      'company': company,
      'location': location,
      'description': description,
      'category': category,
      'duration': duration,
      'compensation': compensation,
      'skills': skills,
      'postedBy': postedBy,
      'postedByName': postedByName,
      'createdAt': DateTime.now().toIso8601String(),
      'isVerified': false,
    });
  }

  Stream<List<OpportunityModel>> streamOpportunities() {
    return _firestore
        .collection('opportunities')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => OpportunityModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<void> applyToOpportunity({
    required String opportunityId,
    required String opportunityTitle,
    required String studentId,
    required String studentName,
    required String studentEmail,
  }) async {
    await _firestore.collection('applications').add({
      'opportunityId': opportunityId,
      'opportunityTitle': opportunityTitle,
      'studentId': studentId,
      'studentName': studentName,
      'studentEmail': studentEmail,
      'status': 'Submitted',
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Stream<List<ApplicationModel>> streamApplicationsForStudent(
    String studentId,
  ) {
    return _firestore
        .collection('applications')
        .where('studentId', isEqualTo: studentId)
        .snapshots()
        .map((snapshot) {
          final applications = snapshot.docs
              .map((doc) => ApplicationModel.fromMap(doc.id, doc.data()))
              .toList();

          applications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return applications;
        });
  }

  Future<bool> alreadyApplied({
    required String studentId,
    required String opportunityId,
  }) async {
    final snapshot = await _firestore
        .collection('applications')
        .where('studentId', isEqualTo: studentId)
        .get();

    return snapshot.docs.any(
      (doc) => doc.data()['opportunityId'] == opportunityId,
    );
  }
}
