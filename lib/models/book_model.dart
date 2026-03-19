import 'package:cloud_firestore/cloud_firestore.dart';

class BookModel {
  final String id;
  final String title;
  final String author;
  final String isbn;
  final int quantity;
  final bool isIssued;
  final String imagePath;
  final DateTime createdAt;

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.isbn,
    required this.quantity,
    required this.isIssued,
    required this.imagePath,
    required this.createdAt,
  });

  BookModel copyWith({
    String? id,
    String? title,
    String? author,
    String? isbn,
    int? quantity,
    bool? isIssued,
    String? imagePath,
    DateTime? createdAt,
  }) {
    return BookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      isbn: isbn ?? this.isbn,
      quantity: quantity ?? this.quantity,
      isIssued: isIssued ?? this.isIssued,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'isbn': isbn,
      'quantity': quantity,
      'isIssued': isIssued,
      'imagePath': imagePath,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory BookModel.fromMap(String id, Map<String, dynamic> map) {
    final timestamp = map['createdAt'];
    return BookModel(
      id: id,
      title: map['title'] as String? ?? '',
      author: map['author'] as String? ?? '',
      isbn: map['isbn'] as String? ?? '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      isIssued: map['isIssued'] as bool? ?? false,
      imagePath: map['imagePath'] as String? ?? 'assets/images/image1.jpg',
      createdAt: timestamp is Timestamp ? timestamp.toDate() : DateTime.now(),
    );
  }
}
