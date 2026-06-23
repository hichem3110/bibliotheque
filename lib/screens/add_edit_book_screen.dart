import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/book.dart';
import '../services/book_service.dart';

class AddEditBookScreen extends StatefulWidget {
  final Book? book;

  const AddEditBookScreen({super.key, this.book});

  @override
  State<AddEditBookScreen> createState() => _AddEditBookScreenState();
}

class _AddEditBookScreenState extends State<AddEditBookScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _yearController;
  late TextEditingController _descriptionController;
  String _category = 'Fiction'; // Default
  String? _imagePath;
  final BookService _bookService = BookService();
  bool _isLoading = false;

  final List<String> _categories = ['Fiction', 'Non-Fiction', 'Science', 'History', 'Jeunesse', 'Autre'];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.book?.title ?? '');
    _authorController = TextEditingController(text: widget.book?.author ?? '');
    _yearController = TextEditingController(text: widget.book?.year.toString() ?? '');
    _descriptionController = TextEditingController(text: widget.book?.description ?? '');
    if (widget.book?.category != null && _categories.contains(widget.book!.category)) {
      _category = widget.book!.category;
    }
    _imagePath = widget.book?.imageUrl;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _yearController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
      });
    }
  }

  Future<void> _saveBook() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    String? imageUrl = _imagePath;

    // Si une nouvelle image a été sélectionnée (chemin local), on l'upload
    if (_imagePath != null && !_imagePath!.startsWith('http')) {
      imageUrl = await _bookService.uploadImage(File(_imagePath!));
    }

    final newBook = Book(
      id: widget.book?.id ?? '', // ID is ignored for add
      title: _titleController.text,
      author: _authorController.text,
      year: int.parse(_yearController.text),
      description: _descriptionController.text,
      category: _category,
      imageUrl: imageUrl,
    );

    try {
      if (widget.book == null) {
        await _bookService.addBook(newBook);
      } else {
        await _bookService.updateBook(newBook);
      }
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Column(
           children: [
             const Icon(Icons.account_balance, color: Colors.blue, size: 30),
             const Text("Gestion Bibliothèque", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))
           ],
         ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
               Text(
                widget.book == null ? 'Ajouter un livre' : 'Modifier un livre',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Titre',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (value) => value!.isEmpty ? 'Veuillez entrer un titre' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _authorController,
                decoration: InputDecoration(
                  labelText: 'Auteur',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (value) => value!.isEmpty ? 'Veuillez entrer un auteur' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _yearController,
                decoration: InputDecoration(
                  labelText: 'Année',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Veuillez entrer une année' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                maxLines: 3,
              ),
               const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: InputDecoration(
                  labelText: 'Catégorie',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (value) => setState(() => _category = value!),
              ),
              const SizedBox(height: 24),
              const Text("Photo", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(10),
                    image: _imagePath != null
                        ? DecorationImage(
                            image: _imagePath!.startsWith('http') 
                                ? NetworkImage(_imagePath!) 
                                : FileImage(File(_imagePath!)) as ImageProvider,
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _imagePath == null
                      ? const Center(child: Icon(Icons.add_a_photo, size: 40, color: Colors.grey))
                      : null,
                ),
              ),
              const SizedBox(height: 32),
              _isLoading 
                  ? const Center(child: CircularProgressIndicator())
                  : Row(
                    children: [
                       Expanded(
                         child: ElevatedButton(
                          onPressed: _saveBook,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(widget.book == null ? 'Ajouter' : 'Enregistrer'),
                                                 ),
                       ),
                       if (widget.book != null) ...[
                         const SizedBox(width: 16),
                         Expanded(
                           child: ElevatedButton(
                           onPressed: () => Navigator.pop(context),
                           style: ElevatedButton.styleFrom(
                             backgroundColor: Colors.red,
                             foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                           ),
                           child: const Text('Annuler'),
                           ),
                         )
                       ]
                    ],
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
