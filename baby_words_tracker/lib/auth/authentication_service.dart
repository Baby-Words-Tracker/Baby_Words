import 'package:baby_words_tracker/pages/new_auth_gate.dart';
import 'package:baby_words_tracker/util/safe_synchronizer.dart';
import 'package:baby_words_tracker/util/user_roles.dart';
import 'package:collection/collection.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart';

class AuthenticationService extends ChangeNotifier {
  final FirebaseAuth _firebaseAuthInstance;
  late final SafeSynchronizer _safeSynchronizer;

  User? _user;
  Map<String, dynamic>? _customClaims;

  AuthenticationService(this._firebaseAuthInstance) {
    _safeSynchronizer = SafeSynchronizer(_fetchCustomClaims);

    _firebaseAuthInstance.userChanges().listen((User? user) {
      debugPrint("AuthenticationService: User change detected");

      if ((_user == null && user != null) ||
          (_user != null && user == null) ||
          _user?.uid != user?.uid ||
          _user?.email != user?.email ||
          _user?.displayName != user?.displayName ||
          _user?.emailVerified != user?.emailVerified) {
        debugPrint(
            'AuthenticationService: User update -> uid:${user?.uid} email: ${user?.email} displayName: ${user?.displayName} emailVerified:${user?.emailVerified}');

        _user = user;
        notifyListeners(); // Only notify listeners if relevant fields have changed
      } else {
        debugPrint(
            'AuthenticationService: No Change -> uid:${_user?.uid} email: ${_user?.email} displayName: ${_user?.displayName}');
        _user = user;
      }

      _safeSynchronizer.safeSynchronize();
    });
  }

  Future<void> _fetchCustomClaims([bool forceRefresh = false]) async {
    if (_user != null) {
      try {
        final idTokenResult = await _user!.getIdTokenResult(forceRefresh);
        var oldClaims = _customClaims;
        _customClaims = idTokenResult.claims;
        if (!(const DeepCollectionEquality())
            .equals(oldClaims, _customClaims)) {
          debugPrint(
              'AuthenticationService: Custom claims updated with new values');
          notifyListeners();
        } else {
          debugPrint(
              'AuthenticationService: Custom claims unchanged, no need to notify listeners');
        }
      } catch (e) {
        debugPrint('Error fetching custom claims: $e');
        _customClaims = null;
        notifyListeners();
      }
    } else {
      _customClaims = null;
      notifyListeners();
      debugPrint('User is null, cannot fetch custom claims');
    }
  }

  // forces a refresh of the user's custom claims
  Future<void> refreshUserClaims() async {
    await _fetchCustomClaims(true);
  }

  Future<void> signOut() async {
    try {
      await _firebaseAuthInstance.signOut();
      Navigator.pushReplacement(
        context as BuildContext, MaterialPageRoute(builder: (context) => NewAuthGate()));
      _user = null;
      _customClaims = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Error signing out: $e');
    }
  }
  /// Sends a verification email to the current user
  Future<void> sendEmailVerification() async {
    final currentUser = _firebaseAuthInstance.currentUser;
    if (currentUser == null) {
      throw Exception('No user signed in');
    }

    if (currentUser.emailVerified) {
      debugPrint('AuthenticationService: Email already verified');
      return;
    }

    try {
      await currentUser.sendEmailVerification();
      debugPrint('AuthenticationService: Verification email sent');
    } catch (e) {
      debugPrint('AuthenticationService: Failed to send verification email: $e');
      rethrow;
    }
  }

  /// Reloads the user from Firebase to get the latest emailVerified status
  Future<void> reloadUser() async {
    final currentUser = _firebaseAuthInstance.currentUser;
    if (currentUser == null) return;

    try {
      await currentUser.reload();
      _user = _firebaseAuthInstance.currentUser;
      notifyListeners();
    } catch (e) {
      debugPrint('AuthenticationService: Failed to reload user: $e');
    }
  }

/// Returns whether the current user’s email is verified
bool get isEmailVerified => _user?.emailVerified ?? false;

  User? get user => _user;

  /// Returns the custom claims of the authenticated user as a raw map.
  /// Use getUserRolesFromClaims from the UserRoles enum to get the roles from the claims.
  Map<String, dynamic>? get customClaims => _customClaims;

  List<UserRole> get roles {
    return getUserRolesFromClaims(_customClaims ?? {});
  }

  String? get userId => _user?.uid;
  String? get userName => _user?.displayName;
  String? get userEmail => _user?.email;

  bool get isAuthenticated => _user != null;
}
