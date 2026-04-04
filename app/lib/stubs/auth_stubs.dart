/// No-op stubs for Google Sign-In and Sign In With Apple packages
/// removed from pubspec.yaml. Compile-only, never executes at runtime.
library;

// ---------------------------------------------------------------------------
// google_sign_in
// ---------------------------------------------------------------------------

class GoogleSignIn {
  final List<String> scopes;
  GoogleSignIn({this.scopes = const []});

  Future<GoogleSignInAccount?> signIn() async => null;
  Future<GoogleSignInAccount?> signInSilently() async => null;
  Future<void> signOut() async {}
}

class GoogleSignInAccount {
  final String? email;
  final String? displayName;
  GoogleSignInAccount({this.email, this.displayName});

  Future<GoogleSignInAuthentication> get authentication async {
    return GoogleSignInAuthentication._();
  }
}

class GoogleSignInAuthentication {
  final String? accessToken;
  final String? idToken;
  GoogleSignInAuthentication._({this.accessToken, this.idToken});
}

// ---------------------------------------------------------------------------
// sign_in_with_apple
// ---------------------------------------------------------------------------

class SignInWithApple {
  static Future<AuthorizationCredentialAppleID> getAppleIDCredential({
    required List<AppleIDAuthorizationScopes> scopes,
    String? nonce,
  }) async {
    return AuthorizationCredentialAppleID._();
  }
}

class AuthorizationCredentialAppleID {
  final String? identityToken;
  final String? authorizationCode;
  final String? givenName;
  final String? familyName;
  final String? email;
  AuthorizationCredentialAppleID._({
    this.identityToken,
    this.authorizationCode,
    this.givenName,
    this.familyName,
    this.email,
  });
}

enum AppleIDAuthorizationScopes {
  email,
  fullName,
}
