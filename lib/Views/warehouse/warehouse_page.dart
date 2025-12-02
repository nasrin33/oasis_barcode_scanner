import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:oasis_barcode/Views/dashboard/password_hash.dart';
import 'package:oasis_barcode/Widgets/reusable/filename_validator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WarehousePage extends StatefulWidget {
  const WarehousePage({super.key});

  @override
  State<WarehousePage> createState() => _WarehousePageState();
}

class _WarehousePageState extends State<WarehousePage> {
  List warehouses = [];

  @override
  void initState() {
    super.initState();
    loadList();
  }

  Future<void> loadList() async {
    warehouses = await getWarehouses();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Warehouses"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              showCreateWarehouseDialog(context, loadList);
            },
          ),
        ],
      ),
      body: warehouses.isEmpty
          ? const Center(child: Text("No warehouses found"))
          : ListView.builder(
              itemCount: warehouses.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(warehouses[index]["name"]),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      showDeleteWarehouseDialog(
                        context,
                        index,
                        () async {
                          await deleteWarehouse(index);
                          await loadList();
                        },
                      );
                    },
                  ),
                );
              },
            ),
    );
  }

  Future<void> showCreateWarehouseDialog(
      BuildContext context, VoidCallback onSaved) async {
    TextEditingController warehouseController = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Create New Warehouse"),
          content: TextFormField(
            controller: warehouseController,
            inputFormatters: [fileNameFormatter],
            decoration: const InputDecoration(
              labelText: "Warehouse Name",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                String name = warehouseController.text.trim();

                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Name cannot be empty")),
                  );
                  return;
                }

                await saveWarehouse(name);
                onSaved(); // refresh list

                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Warehouse Created: $name")),
                );
              },
              child: const Text("Create"),
            ),
          ],
        );
      },
    );
  }

  
  Future<List<dynamic>> getWarehouses() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString("warehouses");

    return raw != null ? jsonDecode(raw) : [];
  }

  Future<void> saveWarehouse(String name) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? raw = prefs.getString("warehouses");
    List<dynamic> list = raw != null ? jsonDecode(raw) : [];

    list.add({"name": name});

    await prefs.setString("warehouses", jsonEncode(list));
  }


  Future<void> showDeleteWarehouseDialog(
  BuildContext context,
  int index,
  Future<void> Function() onDelete,
) async {
  TextEditingController passwordController = TextEditingController();

  await showDialog(
    context: context,
    builder: (_) {
      return AlertDialog(
        title: const Text("Enter Password"),
        content: TextField(
          controller: passwordController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: "Password",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              SharedPreferences prefs = await SharedPreferences.getInstance();

              // Saved hashed password
              String savedPassword = prefs.getString("password") ?? "";

              // User input
              String enteredPass = passwordController.text.trim();
              String enteredHash = hashPassword(enteredPass);

              if (enteredHash != savedPassword) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Incorrect password")),
                );
                return;
              }

              // Close dialog
              Navigator.pop(context);

              // Perform delete
              await onDelete();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Warehouse deleted")),
              );
            },
            child: const Text("Verify & Delete"),
          ),
        ],
      );
    },
  );
}


  Future<void> deleteWarehouse(int index) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? raw = prefs.getString("warehouses");
    List<dynamic> list = raw != null ? jsonDecode(raw) : [];

    list.removeAt(index);

    await prefs.setString("warehouses", jsonEncode(list));
  }


}
