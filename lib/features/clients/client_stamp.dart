import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Who made a client write (2026-12-19, change log): the `clientLogged`
/// function puts this person on the client's log entry. Rules allow only
/// one's own uid at the server time. Add it to every client write.
Map<String, Object?> clientChangeStamp() => {
      'changedBy': FirebaseAuth.instance.currentUser?.uid,
      'changedAt': FieldValue.serverTimestamp(),
    };
