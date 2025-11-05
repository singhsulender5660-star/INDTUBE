import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:myapp/services/auth_service.dart';
import 'package:myapp/services/google_sign_in_service.dart';

import 'auth_service_test.mocks.dart';
import 'fake_google_sign_in_service.dart';

@GenerateMocks([FirebaseAuth, UserCredential])
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('AuthService', () {
    late AuthService authService;
    late MockFirebaseAuth mockFirebaseAuth;
    late GoogleSignInService fakeGoogleSignInService;

    setUp(() {
      mockFirebaseAuth = MockFirebaseAuth();
      fakeGoogleSignInService = FakeGoogleSignInService();
      authService = AuthService(
        firebaseAuth: mockFirebaseAuth,
        googleSignInService: fakeGoogleSignInService,
      );
    });

    test('signInWithGoogle returns UserCredential on success', () async {
      final mockUserCredential = MockUserCredential();
      when(mockFirebaseAuth.signInWithCredential(any))
          .thenAnswer((_) async => mockUserCredential);

      final result = await authService.signInWithGoogle();

      expect(result, isA<UserCredential>());
    });
  });
}
