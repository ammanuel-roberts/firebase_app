import 'package:cloud_firestore/cloud_firestore.dart';
import 'item.dart';

class ItemService {
  final itemsRef = FirebaseFirestore.instance.collection('items');

  Future<void> addItem(Item item) async {
    await itemsRef.add(item.toMap());
  }

  Stream<List<Item>> streamItems() {
    return itemsRef.snapshots().map((snap) {
      List<Item> list = [];
      for (var doc in snap.docs) {
        list.add(Item.fromMap(doc.id, doc.data()));
      }
      return list;
    });
  }

  Future<void> updateItem(Item item) async {
    await itemsRef.doc(item.id).update(item.toMap());
  }

  Future<void> deleteItem(String id) async {
    await itemsRef.doc(id).delete();
  }
}
