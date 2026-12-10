import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firebaseAuthProvider = Provider<FirebaseAuth?>((ref) => null);
final accountUidProvider = Provider<String?>((ref) => null);
final accountEmailProvider = Provider<String?>((ref) => null);
final accountDisplayNameProvider = Provider<String?>((ref) => null);
final openLegacyDataProvider = Provider<void Function()?>((ref) => null);
final leaveAccountProvider = Provider<Future<void> Function()?>((ref) => null);
