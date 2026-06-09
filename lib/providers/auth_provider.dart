import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../services/seed_service.dart';

final authServiceProvider = Provider<AuthService>((_) => AuthService());

final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authServiceProvider).authStateChanges,
);

// Siembra categorías por defecto la primera vez que el usuario inicia sesión.
final userInitProvider = FutureProvider.family<void, String>((ref, uid) async {
  await SeedService().seedDefaultCategoriesIfEmpty(uid);
});
