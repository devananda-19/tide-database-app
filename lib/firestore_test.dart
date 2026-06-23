import 'dart:developer' as developer;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

Future<void> testFirestore() async {
  try {
    await FirebaseFirestore.instance.collection('test').add({
      'message': 'Hello Firebase',
      'createdAt': DateTime.now(),
    });

    // debugPrint is preferred over print for Flutter production code
    debugPrint('Firestore write success');
  } catch (e, stackTrace) {
    // developer.log gives you a clean way to log errors with stack traces
    developer.log(
      'Firestore error occurred',
      error: e,
      stackTrace: stackTrace,
      name: 'firestore.test',
    );
  }
}