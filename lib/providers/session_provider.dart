import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SessionProvider extends ChangeNotifier {
  User? _user;

  bool _isLoading = false;
  bool _initialised = false;
  bool _disposed = false;

  String? _errorMessage;

  StreamSubscription<User?>? _authSubscription;

  final bool isFirebaseConnected;

  SessionProvider({required this.isFirebaseConnected}) {
    if (isFirebaseConnected) {
      listenToAuthChanges();
    } else {
      _initialised = true;
    }
  }

  // Getters
  User? get user => _user;

  bool get isLoading => _isLoading;

  bool get initialised => _initialised;

  bool get isLoggedIn => _user != null;

  String? get errorMessage => _errorMessage;

  // Notify widgets safely
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // Task 2 - Persistent Authentication
  void listenToAuthChanges() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen(
      (User? currentUser) {
        _user = currentUser;
        _initialised = true;

        _notify();
      },

      onError: (Object error) {
        _user = null;
        _initialised = true;

        _errorMessage = "Unable to check login status.";

        _notify();
      },
    );
  }

  void _startLoading() {
    _isLoading = true;
    _errorMessage = null;
    _notify();
  }

  void _stopLoading() {
    _isLoading = false;
    _notify();
  }

  // Task 1 and Task 3 - Signup
  Future<bool> signUp({
    required String name,
    required String email,
    required String city,
    required String role,
    required String password,
  }) async {
    if (_isLoading) return false;

    if (!isFirebaseConnected) {
      _errorMessage = "Firebase is unavailable.";
      _notify();
      return false;
    }

    _startLoading();

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );

      final newUser = credential.user!;

      _user = newUser;

      // Create Firestore profile
      await FirebaseFirestore.instance
          .collection("users")
          .doc(newUser.uid)
          .set({
            "name": name.trim(),
            "email": newUser.email,
            "city": city.trim(),
            "role": role,
            "createdAt": FieldValue.serverTimestamp(),
          });

      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = getErrorMessage(e.code);

      return false;
    } on FirebaseException catch (e) {
      _errorMessage =
          "Account created, but the profile could not be saved. "
          "Open your profile to complete it.";

      debugPrint("Firestore error: ${e.code}");

      return false;
    } catch (e) {
      _errorMessage = "Unable to complete registration.";

      return false;
    } finally {
      _stopLoading();
    }
  }

  // Task 1 - Login
  Future<bool> login({required String email, required String password}) async {
    if (_isLoading) return false;

    if (!isFirebaseConnected) {
      _errorMessage = "Firebase is unavailable.";
      _notify();
      return false;
    }

    _startLoading();

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      _user = credential.user;

      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = getErrorMessage(e.code);

      return false;
    } catch (e) {
      _errorMessage = "Unable to login. Please try again.";

      return false;
    } finally {
      _stopLoading();
    }
  }

  // Task 1 - Logout
  Future<bool> logout() async {
    if (_isLoading) return false;

    if (!isFirebaseConnected) {
      _errorMessage = "Firebase is unavailable.";
      _notify();
      return false;
    }

    _startLoading();

    try {
      await FirebaseAuth.instance.signOut();

      _user = null;

      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = getErrorMessage(e.code);

      return false;
    } catch (e) {
      _errorMessage = "Unable to logout. Please try again.";

      return false;
    } finally {
      _stopLoading();
    }
  }

  // Friendly authentication error messages
  String getErrorMessage(String code) {
    switch (code) {
      case "email-already-in-use":
        return "This email is already registered.";

      case "invalid-email":
        return "Please enter a valid email address.";

      case "invalid-credential":
      case "wrong-password":
      case "user-not-found":
        return "Incorrect email or password.";

      case "weak-password":
        return "Please choose a stronger password.";

      case "user-disabled":
        return "Your account has been disabled.";

      case "network-request-failed":
        return "Please check your internet connection.";

      case "too-many-requests":
        return "Too many attempts. Please try again later.";

      case "operation-not-allowed":
        return "Email and password authentication is disabled.";

      default:
        return "Authentication failed. Please try again.";
    }
  }

  void clearError() {
    _errorMessage = null;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _authSubscription?.cancel();

    super.dispose();
  }
}
