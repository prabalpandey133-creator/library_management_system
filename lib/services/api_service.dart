import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/book_model.dart';

class ApiService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Stream<List<BookModel>> streamBooks() {
    return _firestore
        .collection('books')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BookModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<void> addBook(BookModel book) async {
    _setLoading(true);
    try {
      await _firestore.collection('books').add(book.toMap());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateBook(BookModel book) async {
    _setLoading(true);
    try {
      await _firestore.collection('books').doc(book.id).update(book.toMap());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteBook(String id) async {
    _setLoading(true);
    try {
      await _firestore.collection('books').doc(id).delete();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> toggleIssueStatus(BookModel book) async {
    _setLoading(true);
    try {
      await _firestore.collection('books').doc(book.id).update({
        'isIssued': !book.isIssued,
      });
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
