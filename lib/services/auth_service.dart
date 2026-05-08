import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/auth_response.dart';

class AuthService {
  FirebaseAuth? get _auth =>
      Firebase.apps.isNotEmpty ? FirebaseAuth.instance : null;

  // Sign in anonymously (for a simplified kids flow, but with Firebase backend)
  Future<AuthResponse> signInAnonymously({
    required String childName,
    required int childAge,
  }) async {
    try {
      if (childName.trim().isEmpty) {
        return AuthResponse.failure('Le prénom est obligatoire.');
      }

      if (childAge < 2 || childAge > 12) {
        return AuthResponse.failure('L’âge doit être entre 2 et 12 ans.');
      }

      final auth = _auth;
      if (auth == null) {
        return AuthResponse.failure(
            'Firebase n’est pas initialisé dans ce contexte.');
      }

      final UserCredential userCredential = await auth.signInAnonymously();
      final User? user = userCredential.user;

      if (user != null) {
        // We could also store name/age in Firebase Profile if needed
        await user.updateDisplayName(childName);

        return AuthResponse.success(
          userId: user.uid,
          childName: childName.trim(),
          childAge: childAge,
        );
      }

      return AuthResponse.failure('Impossible de créer le compte.');
    } catch (e) {
      return AuthResponse.failure('Erreur d\'authentification: $e');
    }
  }

  Future<void> signOut() async {
    await _auth?.signOut();
  }

  User? get currentUser => _auth?.currentUser;

  Stream<User?> get authStateChanges =>
      _auth?.authStateChanges() ?? const Stream<User?>.empty();
}
