import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:myapp/services/auth_service.dart';
import 'package:myapp/services/google_sign_in_service.dart';

import 'auth_service_test.mocks.dart';

// Add firebase_auth.AuthCredential to the list of mocks
@GenerateMocks([
  firebase_auth.FirebaseAuth,
  firebase_auth.UserCredential,
  firebase_auth.User,
  GoogleSignInService,
  firebase_auth.AuthCredential, // Added this line
])
void main() {
  late AuthService authService;
  late MockFirebaseAuth mockFirebaseAuth;
  late MockGoogleSignInService mockGoogleSignInService;

  setUp(() {
    mockFirebaseAuth = MockFirebaseAuth();
    mockGoogleSignInService = MockGoogleSignInService();
    authService = AuthService(
      firebaseAuth: mockFirebaseAuth,
      googleSignInService: mockGoogleSignInService,
    );
  });

  group('AuthService', () {
    test('signInWithGoogle success', () async {
      // 1. Create mock credentials
      final mockAuthCredential = MockAuthCredential();
      final mockUserCredential = MockUserCredential();

      // 2. Mock the Google sign-in to return the AuthCredential
      when(mockGoogleSignInService.signIn()).thenAnswer((_) async => mockAuthCredential);

      // 3. Mock Firebase signInWithCredential to return a UserCredential
      when(mockFirebaseAuth.signInWithCredential(mockAuthCredential))
          .thenAnswer((_) async => mockUserCredential);

      // 4. Call the method under test
      final result = await authService.signInWithGoogle();

      // 5. Verify the result and interactions
      expect(result, isA<firebase_auth.UserCredential>());
      expect(result, equals(mockUserCredential));
      verify(mockGoogleSignInService.signIn()).called(1);
      verify(mockFirebaseAuth.signInWithCredential(mockAuthCredential)).called(1);
    });

    test('signInWithGoogle returns null when Google sign-in is canceled', () async {
      // Mock the Google sign-in to return null
      when(mockGoogleSignInService.signIn()).thenAnswer((_) async => null);

      final result = await authService.signInWithGoogle();

      expect(result, isNull);
      // Ensure firebaseAuth.signInWithCredential is not called
      verifyNever(mockFirebaseAuth.signInWithCredential(any));
    });

    test('signInWithGoogle throws when Google sign-in fails', () async {
      // Mock the Google sign-in to throw an exception
      when(mockGoogleSignInService.signIn()).thenThrow(Exception('mock_exception'));

      // Expect an exception to be thrown
      expect(() => authService.signInWithGoogle(), throwsException);
    });

    test('signOut completes successfully', () async {
      // Mock the signOut methods to complete without error
      when(mockFirebaseAuth.signOut()).thenAnswer((_) async {});
      when(mockGoogleSignInService.signOut()).thenAnswer((_) async {});

      // Call the method and expect it to complete without throwing
      await authService.signOut();

      // Verify that both signOut methods were called
      verify(mockFirebaseAuth.signOut()).called(1);
      verify(mockGoogleSignInService.signOut()).called(1);
    });
  });
}
