import 'package:flutter_task/core/db/db_helper.dart';
import 'package:flutter_task/data/models/local_user_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  AuthBloc() : super(Unauthenticated()) {
    on<CheckAuthStatus>((event, emit) {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(Unauthenticated());
      }
    });

    on<SignInWithGoogle>((event, emit) async {
      emit(AuthLoading());
      try {
        final account = await _googleSignIn.authenticate();

        final auth = await account.authentication;
        final idToken = auth.idToken;
        if (idToken == null) {
          emit(Unauthenticated());
          return;
        }

        final credential = GoogleAuthProvider.credential(idToken: idToken);
        final userCredential = await _firebaseAuth.signInWithCredential(
          credential,
        );

        final user = userCredential.user;
        if (user != null) {
          final userModel = LocalUserModel.fromFirebase(user);
          await DBHelper().insertUser(userModel);
          emit(Authenticated(user));
        } else {
          emit(Unauthenticated());
        }
      } on GoogleSignInException catch (_) {
        emit(Unauthenticated());
      } catch (e) {
        print("Google Sign-In error: $e");
        emit(Unauthenticated());
      }
    });

    on<SignOut>((event, emit) async {
      await _googleSignIn.signOut();
      await _firebaseAuth.signOut();
      await DBHelper().deleteUser();
      emit(Unauthenticated());
    });
  }
}
