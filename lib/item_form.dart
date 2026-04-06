import 'package:flutter/material.dart';
import 'item.dart';
import 'item_service.dart';

class ItemForm extends StatefulWidget {
  final Item? oldItem;

  ItemForm({this.oldItem});

  @override
  State<ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends State<ItemForm> {
  var service = ItemService();

  var nameBox = TextEditingController();
  var qtyBox = TextEditingController();
  var priceBox = TextEditingController();

  String msg = '';

  @override
  void initState() {
    super.initState();
    if (widget.oldItem != null) {
      nameBox.text = widget.oldItem!.name;
      qtyBox.text = widget.oldItem!.qty.toString();
      priceBox.text = widget.oldItem!.price.toString();
    }
  }

  @override
  void dispose() {
    nameBox.dispose();
    qtyBox.dispose();
    priceBox.dispose();
    super.dispose();
  }

  void saveIt() async {
    String n = nameBox.text.trim();
    String q = qtyBox.text.trim();
    String p = priceBox.text.trim();

    if (n.isEmpty || q.isEmpty || p.isEmpty) {
      setState(() {
        msg = 'Please fill out all fields.';
      });
      return;
    }

    int? num1 = int.tryParse(q);
    if (num1 == null || num1 < 0) {
      setState(() {
        msg = 'Quantity needs to be a number like 0, 1, 2...';
      });
      return;
    }

    double? num2 = double.tryParse(p);
    if (num2 == null || num2 < 0) {
      setState(() {
        msg = 'Price needs to be a valid number.';
      });
      return;
    }

    setState(() {
      msg = '';
    });

    Item newItem = Item(
      id: widget.oldItem?.id ?? '',
      name: n,
      qty: num1,
      price: num2,
    );

    if (widget.oldItem == null) {
      await service.addItem(newItem);
    } else {
      await service.updateItem(newItem);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    bool editing = widget.oldItem != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Edit Item' : 'Add Item'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameBox,
              decoration: InputDecoration(
                labelText: 'Item Name',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 12),
            TextField(
              controller: qtyBox,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 12),
            TextField(
              controller: priceBox,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Price',
                prefixText: '\$',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            if (msg.isNotEmpty)
              Text(msg, style: TextStyle(color: Colors.red)),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: saveIt,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                minimumSize: Size(double.infinity, 48),
              ),
              child: Text(editing ? 'Save Changes' : 'Add Item'),
            ),
          ],
        ),
      ),
    );
  }
}