import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/book_service.dart';
import '../models/book.dart';
import '../widgets/book_card.dart';
import '../providers/auth_provider.dart';
import 'add_edit_book_screen.dart';
import 'book_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bookService = BookService();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
         centerTitle: true,
         title: Column(
           children: [
             const Icon(Icons.account_balance, color: Colors.blue, size: 30),
             const Text("Gestion Bibliothèque", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))
           ],
         ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Book>>(
        stream: bookService.getBooks(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
             print(snapshot.error);
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final books = snapshot.data ?? [];

          if (books.isEmpty) {
            return const Center(child: Text('Aucun livre trouvé.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              return BookCard(
                book: book,
                onInfo: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => BookDetailScreen(book: book)),
                  );
                },
                onEdit: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => AddEditBookScreen(book: book)),
                  );
                },
                onDelete: () {
                   // Confirm delete
                   showDialog(context: context, builder: (context) => AlertDialog(
                     title: const Text("Supprimer"),
                     content: const Text("Êtes-vous sûr de vouloir supprimer ce livre?"),
                     actions: [
                       TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
                       TextButton(onPressed: () {
                         bookService.deleteBook(book.id);
                         Navigator.pop(context);
                       }, child: const Text("Supprimer", style: TextStyle(color: Colors.red))),
                     ],
                   ));
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditBookScreen()),
          );
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
