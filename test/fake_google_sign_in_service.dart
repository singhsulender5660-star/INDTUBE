import 'package:firebase_auth/firebase_auth.dart';
import 'package:myapp/services/google_sign_in_service.dart';
import 'package:mockito/mockito.dart';

class FakeGoogleSignInService extends Mock implements GoogleSignInService {
  @override
  Future<AuthCredential?> signIn() async {
    return MockAuthCredential();
  }
}

class MockAuthCredential extends Mock implements AuthCredential {}
