import 'package:cloud_firestore/cloud_firestore.dart';

class JobService {

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  Stream<QuerySnapshot> getJobs() {

    return firestore
        .collection("opportunities")
        .snapshots();

  }

}