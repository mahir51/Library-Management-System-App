import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class BorrowReturnPage extends StatefulWidget {
  @override
  _BorrowReturnPageState createState() => _BorrowReturnPageState();
}

class _BorrowReturnPageState extends State<BorrowReturnPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _updateBookAvailability(String bookId, String newAvailability) {
    _firestore.collection('books').doc(bookId).update({'availability': newAvailability});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Borrow & Return', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black), // Ensures back button is black
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: StreamBuilder<QuerySnapshot>(
          stream: _firestore.collection('books').snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Center(child: CircularProgressIndicator());
            }

            final books = snapshot.data!.docs;
            // Safe filtering
            final availableBooks = books.where((book) {
                final data = book.data() as Map<String, dynamic>;
                return data.containsKey('availability') && data['availability'] == 'available';
            }).toList();
            final borrowedBooks = books.where((book) {
                final data = book.data() as Map<String, dynamic>;
                return data.containsKey('availability') && data['availability'] != 'available';
            }).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
                  child: Text('Borrow Books', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: availableBooks.length,
                    itemBuilder: (context, index) {
                      final book = availableBooks[index];
                      return BorrowBookCard(
                        title: book['title'],
                        author: book['author'],
                        action: 'Borrow',
                        onPressed: () => _updateBookAvailability(book.id, 'borrowed'),
                      );
                    },
                  ),
                ),
                SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Text('Return Books', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: borrowedBooks.length,
                    itemBuilder: (context, index) {
                      final book = borrowedBooks[index];
                      return BorrowBookCard(
                        title: book['title'],
                        author: book['author'],
                        action: 'Return',
                        onPressed: () => _updateBookAvailability(book.id, 'available'),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class BorrowBookCard extends StatelessWidget {
  final String title;
  final String author;
  final String action;
  final VoidCallback onPressed;

  BorrowBookCard({
    required this.title,
    required this.author,
    required this.action,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  Text(
                    author,
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ],
              ),
            ),
            SizedBox(width: 16),
            ElevatedButton(
              onPressed: onPressed,
              child: Text(action, style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: action == 'Borrow' ? Colors.orange : Colors.blueGrey,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
