import 'package:chat/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreSevice();

  User? get currentUser => _auth.currentUser;
  String? get currentUserId => _auth.currentUser?.uid;

  Stream<User?> get  authStateChanges => _auth.authStateChanges();

  Future<UserModel> resgisterWithEmailAndPassword(
    String email,
    String password,
    String displayName,
  )async{
    try{
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      User? user = result.user;
      if(user != null){
        await user.updateDisplayName(displayName);
        final userModel = UserModel(
          id: user.uid,
          email: email, 
          displayName: displayName, 
          photoURL: '',
          isOnline: true,
          lastSeen: DateTime.now(), 
          createdAt: DateTime.now(), 
          );

          await _firestoreService.createUser(userModel);
          return userModel;
      }
      return null;
    }catch(e){
      throw Exception('Falied To Register: ${e.toString()}');
    }
  }
  
  Future<void> sendPasswordResetEmail(String email)async {
    try{
      await _auth.sendPasswordResetEmail(email: email);
    }catch(e){
      throw Exception('Falied To Send Password Reset Email: ${e.toString()}');
    }
  }

  Future<void> signOut()async {
    try{
      if(currentUser != null){
        await _firestoreService.updateUserOnlineStatus(currentUserId!, false);
      }
      await _auth.signOut();
    }catch(e){
      throw Exception('Falied To Sign Out: ${e.toString()}');
    }
  }

  Future<void> deleteAccount() async {
    try {
      User? user = _auth.currentUser;
      if(user != null){
        await _firestoreService.deleteUser(user.id);
        await user.delete();
      }
    } catch (e) {
      throw Exception('Falied To Delete Account: ${e.toString()}');
    }
  }
}
