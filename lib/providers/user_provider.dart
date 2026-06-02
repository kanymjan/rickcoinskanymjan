import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';


import '../model/user_model.dart';

class UserProvider with ChangeNotifier {
  UserModel? _userData;
  bool _isLoading = false;
  StreamSubscription<DocumentSnapshot>? _firestoreSubscription;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  UserModel? get userData => _userData;
  bool get isLoading => _isLoading;

  UserProvider() {
    _listenToUser();
  }

  void _listenToUser() {
    _auth.authStateChanges().listen((User? user) {
      _firestoreSubscription?.cancel();
      if (user != null) {
        _isLoading = true;
        notifyListeners();
        _firestoreSubscription = _db
            .collection('user_persons')
            .doc(user.uid)
            .snapshots()
            .listen((snapshot) {
          if (snapshot.exists && snapshot.data() != null) {
            _userData = UserModel.fromMap(snapshot.data()!);
          } else {
            _userData = null;
          }
          _isLoading = false;
          notifyListeners();
        }, onError: (e) {
          _isLoading = false;
          notifyListeners();
        });
      } else {
        _userData = null;
        _isLoading = false;
        notifyListeners();
      }
    });
  }

  Future<void> updateMarketMessage(String newMessage) async {
    String uid = _auth.currentUser!.uid;
    await _db.collection('user_persons').doc(uid).update({
      'message': newMessage,
    });
  }

  Future<void> updateBuyIntent(int toBuy) async {
    String uid = _auth.currentUser!.uid;
    await _db.collection('user_persons').doc(uid).update({'buying': toBuy});
  }

  Future<void> updateSaleIntent(int toSell) async {
    String uid = _auth.currentUser!.uid;
    await _db.collection('user_persons').doc(uid).update({'sales': toSell});
  }

  Future<void> giveRickCoins(String ownerId, int amount) async {
    final buyerId = _auth.currentUser!.uid;
    // if (buyerId == null) return;

    final buyerRef = _db.collection('user_persons').doc(buyerId);
    final ownerRef = _db.collection('user_persons').doc(ownerId);
    try {
      await _db.runTransaction((transaction) async {
        DocumentSnapshot buyerSnapshot = await transaction.get(buyerRef);
        DocumentSnapshot ownerSnapshot = await transaction.get(ownerRef);
        int currentCoins = buyerSnapshot['coins'] ?? 0;
        if (currentCoins >= amount) {
          transaction.update(ownerRef, {'coins': currentCoins - amount});
          transaction.update(buyerRef, {'coins': ownerSnapshot['coins']??0 + amount});
        } else {
          throw Exception("You don't have enough coins");
        }
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateIndividualOffer(int sellOffer, int buyOffer, String partnerId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _db.collection('user_persons').doc(uid).update({
      'individualSell': sellOffer,
      'indivudualBuy': buyOffer,
      'targetPartnerId': partnerId,
    });
  }

  Future<void> acceptIndividualSell(int amount) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || amount <= 0) return;
    final ref = _db.collection('user_persons').doc(uid);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final current = (snap.data()?['coins'] as int?) ?? 0;
      tx.update(ref, {'coins': current + amount});
    });
  }
}
