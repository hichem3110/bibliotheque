import 'package:cloud_firestore/cloud_firestore.dart';

class Book {
  final String id;
  final String title;
  final String author;
  final int year;
  final String description;
  final String category;
  final String? imageUrl;
  // userId removed as per request

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.year,
    required this.description,
    required this.category,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'year': year,
      'description': description,
      'category': category,
      'imageUrl': imageUrl,
    };
  }

  factory Book.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Book(
      id: doc.id,
      title: data['title'] ?? '',
      author: data['author'] ?? '',
      year: data['year'] ?? 0,
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      imageUrl: data['imageUrl'],
    );
  }
}
