import 'package:flutter/material.dart';
import 'item.dart';
import 'item_service.dart';
import 'item_form.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  var service = ItemService();
  String search = '';

  void removeItem(String id) async {
    bool? sure = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete?'),
        content: Text('You sure you want to delete this?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Yes', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (sure == true) {
      await service.deleteItem(id);
    }
  }

  void goAdd() {
    Navigator.push(context, MaterialPageRoute(builder: (ctx) => ItemForm()));
  }

  void goEdit(Item item) {
    Navigator.push(context, MaterialPageRoute(builder: (ctx) => ItemForm(oldItem: item)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Inventory'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          StreamBuilder<List<Item>>(
            stream: service.streamItems(),
            builder: (ctx, snap) {
              int total = snap.data?.length ?? 0;
              return Center(
                child: Padding(
                  padding: EdgeInsets.only(right: 14),
                  child: Text('Items: $total'),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(10),
            child: TextField(
              decoration: InputDecoration(
                labelText: 'Search',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                setState(() {
                  search = val.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Item>>(
              stream: service.streamItems(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Something went wrong'));
                }

                List<Item> list = snapshot.data ?? [];

                if (search.isNotEmpty) {
                  list = list.where((i) => i.name.toLowerCase().contains(search)).toList();
                }

                if (list.isEmpty) {
                  return Center(child: Text('No items yet.'));
                }

                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    Item item = list[i];
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: ListTile(
                        title: Text(item.name),
                        subtitle: Text('Qty: ${item.qty}   Price: \$${item.price.toStringAsFixed(2)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit, color: Colors.teal),
                              onPressed: () => goEdit(item),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => removeItem(item.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: goAdd,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        child: Icon(Icons.add),
      ),
    );
  }
}