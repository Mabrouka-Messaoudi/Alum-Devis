import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import FirebaseAuth
import 'package:omar/models/item.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance; // Get FirebaseAuth instance

  // Helper to get the current user's UID
  String? get currentUserId => _auth.currentUser?.uid;

  // Create user profile
  Future<void> createUserProfile(String uid, Map<String, dynamic> userData) async {
    await _db.collection('users').doc(uid).set(userData, SetOptions(merge: true));
  }

  // Get list of Bars for the current user
  Stream<List<Item>> getBars() {
    final userId = currentUserId;
    if (userId == null) {
      // Return an empty stream or throw an error if user is not logged in
      return Stream.value([]);
    }
    return _db
        .collection('users')
        .doc(userId)
        .collection('bars')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Item.fromFirestore(doc.data(), doc.id)).toList());
  }

  // Get list of Accessories for the current user
  Stream<List<Item>> getAccessories() {
    final userId = currentUserId;
    if (userId == null) {
      return Stream.value([]);
    }
    return _db
        .collection('users')
        .doc(userId)
        .collection('accessories')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Item.fromFirestore(doc.data(), doc.id)).toList());
  }

  // Get list of Redeau Accessories for the current user
  Stream<List<Item>> getRedeauAccessories() {
    final userId = currentUserId;
    if (userId == null) {
      return Stream.value([]);
    }
    return _db
        .collection('users')
        .doc(userId)
        .collection('redeau_accessories')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Item.fromFirestore(doc.data(), doc.id)).toList());
  }

  // Add an item to a user's subcollection
  Future<void> addItem(String collectionName, Item item) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('User not logged in');
    }
    await _db
        .collection('users')
        .doc(userId)
        .collection(collectionName)
        .add(item.toFirestore());
  }

  // Update an item in a user's subcollection
  Future<void> updateItem(String collectionName, Item item) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('User not logged in');
    }
    await _db
        .collection('users')
        .doc(userId)
        .collection(collectionName)
        .doc(item.id)
        .update(item.toFirestore());
  }

  // Delete an item from a user's subcollection
  Future<void> deleteItem(String collectionName, String itemId) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('User not logged in');
    }
    await _db
        .collection('users')
        .doc(userId)
        .collection(collectionName)
        .doc(itemId)
        .delete();
  }
  // Check if user collections are empty and create default items if they are
  Future<void> checkAndCreateDefaultItems() async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('User not logged in');
    }

    final userDocRef = _db.collection('users').doc(userId);

    // Check if the 'defaultItemsCreated' flag exists and is true
    final userDoc = await userDocRef.get();
    if (userDoc.exists && userDoc.data() != null && userDoc.data()!['defaultItemsCreated'] == true) {
      // Default items have already been created, do nothing
      return;
    }

    // If the flag is not set, check if collections are empty and create defaults
    final barsSnapshot = await userDocRef.collection('bars').limit(1).get();
    if (barsSnapshot.docs.isEmpty) {
      await _createDefaultBars(userDocRef.collection('bars'));
    }

    final accessoriesSnapshot = await userDocRef.collection('accessories').limit(1).get();
    if (accessoriesSnapshot.docs.isEmpty) {
      await _createDefaultAccessories(userDocRef.collection('accessories'));
    }

    final redeauAccessoriesSnapshot = await userDocRef.collection('redeau_accessories').limit(1).get();
    if (redeauAccessoriesSnapshot.docs.isEmpty) {
      await _createDefaultRedeauAccessories(userDocRef.collection('redeau_accessories'));
    }

    // Set the flag to true after creating default items for the first time
    await userDocRef.set({'defaultItemsCreated': true}, SetOptions(merge: true));
  }

  // Helper to create default bars
  Future<void> _createDefaultBars(CollectionReference collectionRef) async {
    final defaultBars = [
      Item(id: '', name: '402 k', price: 10.0),
      Item(id: '', name: '405 k', price: 10.0),
      Item(id: '', name: '102', price: 10.0),
      Item(id: '', name: '148', price: 10.0),
      Item(id: '', name: '100', price: 10.0),
      Item(id: '', name: '404', price: 10.0),
      Item(id: '', name: '22106', price: 10.0),
      Item(id: '', name: '22104', price: 10.0),
    ];
    for (var item in defaultBars) {
      await collectionRef.add(item.toFirestore());
    }
  }

  // Helper to create default accessories
  Future<void> _createDefaultAccessories(CollectionReference collectionRef) async {
    final defaultAccessories = [
      Item(id: '', name: 'Cremon', price: 10),
      Item(id: '', name: 'Piquette', price: 10),
      Item(id: '', name: 'Kit Cremon', price: 10),
      Item(id: '', name: 'Ecair', price: 10),
      Item(id: '', name: 'Pomelle', price: 10),
      Item(id: '', name: 'Bouchon 112', price: 10),
      Item(id: '', name: 'Serrure', price: 10),
      Item(id: '', name: 'Silcon', price: 10),
      Item(id: '', name: 'Join Baitement', price: 10),
      Item(id: '', name: 'Join Vitrage', price: 10),
      Item(id: '', name: 'Vitrage', price: 10),
      Item(id: '', name: 'Kit Verro', price: 10),
      Item(id: '', name: 'Galet', price: 10),
      Item(id: '', name: 'Fermeture', price: 10),
      Item(id: '', name: '40112', price: 10),
      Item(id: '', name: '22112', price: 10),
      Item(id: '', name: '166', price: 10),
      Item(id: '', name: '154', price: 10),
    ];
     for (var item in defaultAccessories) {
      await collectionRef.add(item.toFirestore());
    }
  }

  // Helper to create default redeau accessories
  Future<void> _createDefaultRedeauAccessories(CollectionReference collectionRef) async {
    final defaultRedeauAccessories = [
      Item(id: '', name: 'Rolange axe', price: 10),
      Item(id: '', name: 'axe', price: 10),
      Item(id: '', name: 'moteur', price: 10),
      Item(id: '', name: 'tirent', price: 10),
      Item(id: '', name: 'glissiére', price: 10),
      Item(id: '', name: 'lamet', price: 10),
      Item(id: '', name: 'Lame finale', price: 10),
    ];
     for (var item in defaultRedeauAccessories) {
      await collectionRef.add(item.toFirestore());
    }
  }
}