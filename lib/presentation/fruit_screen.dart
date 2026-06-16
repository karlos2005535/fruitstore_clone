import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/api_service.dart';
import '../data/websocket_service.dart';

class FruitScreen extends StatefulWidget {
  const FruitScreen({super.key});
  @override
  State<FruitScreen> createState() => _FruitScreenState();
}

class _FruitScreenState extends State<FruitScreen> {
  final WebSocketService _wsService = WebSocketService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  List _fruitList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _wsService.connect();
    _fetchFruits();
    _wsService.stream.listen((message) {
      if (message == "REFRESH") _fetchFruits();
    });
  }

  @override
  void dispose() {
    _wsService.dispose();
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _fetchFruits() async {
    try {
      final response = await http.get(
        Uri.parse('http://10.0.2.2/fruit_store_backend/api_get_fruits.php'),
      );
      if (response.statusCode == 200) {
        setState(() {
          _fruitList = json.decode(response.body);
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error Fetch: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteFruit(dynamic id) async {
    await http.post(
      Uri.parse('http://10.0.2.2/fruit_store_backend/api_delete.php'),
      body: {'id': id.toString()},
    );
    _wsService.channel?.sink.add("REFRESH");
  }

  // DIALOG TAMBAH
  void _showAddFruitDialog() {
    _nameController.clear();
    _priceController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Tambah Buah"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Nama Buah"),
            ),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: "Harga"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              await ApiService.addFruit(
                _nameController.text,
                _priceController.text,
              );
              _wsService.channel?.sink.add("REFRESH");
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  // DIALOG EDIT
  void _showEditFruitDialog(Map fruit) {
    _nameController.text = fruit['nama_buah'].toString();
    _priceController.text = fruit['harga'].toString();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Buah"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Nama Buah"),
            ),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: "Harga"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              await http.post(
                Uri.parse('http://10.0.2.2/fruit_store_backend/api_update.php'),
                body: {
                  'id': fruit['id'].toString(),
                  'nama_buah': _nameController.text,
                  'harga': _priceController.text,
                },
              );
              _wsService.channel?.sink.add("REFRESH");
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("FruitStore Pro")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _fruitList.length,
              itemBuilder: (context, index) {
                final fruit = _fruitList[index];
                return ListTile(
                  title: Text(fruit['nama_buah'].toString()),
                  subtitle: Text("Harga: ${fruit['harga'].toString()}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showEditFruitDialog(fruit),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteFruit(fruit['id']),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddFruitDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
