import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminPage extends StatefulWidget {
  @override
  _AdminPageState createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _addBook() {
    if (_titleController.text.isNotEmpty && _authorController.text.isNotEmpty) {
      _firestore.collection('books').add({
        'title': _titleController.text,
        'author': _authorController.text,
        'availability': 'available',
      }).then((_) {
        // Clear the fields and show a confirmation message
        _titleController.clear();
        _authorController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Book added successfully!')),
        );
      }).catchError((error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding book: $error')),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Panel'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add a New Book', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Book Title',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _authorController,
              decoration: InputDecoration(
                labelText: 'Author Name',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _addBook,
              child: Text('Add Book'),
            ),
          ],
        ),
      ),
    );
  }
}
