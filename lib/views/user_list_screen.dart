import 'dart:io';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/db_helper.dart';
import 'user_detail_screen.dart';
import 'add_user_screen.dart';

class UserListScreen extends StatefulWidget {
  @override
  _UserListScreenState createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  List<UserModel> _users = [];

  void _loadUsers() async {
    final data = await DBHelper().getUsers();
    setState(() => _users = data);
  }

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Quản lý tài khoản")),
      body: ListView.builder(
        itemCount: _users.length,
        itemBuilder: (context, index) {
          final user = _users[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundImage: user.imagePath.isNotEmpty 
                  ? FileImage(File(user.imagePath)) 
                  : null,
              child: user.imagePath.isEmpty ? Icon(Icons.person) : null,
            ),
            title: Text(user.name),
            subtitle: Text("ID: ${user.id}"),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => UserDetailScreen(user: user)),
              );
              _loadUsers();
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (context) => AddUserScreen()));
          _loadUsers();
        },
        child: Icon(Icons.add),
      ),
    );
  }
}