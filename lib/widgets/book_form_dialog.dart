import 'package:flutter/material.dart';

import '../models/book_model.dart';

class BookFormDialog extends StatefulWidget {
  final BookModel? initialBook;
  final Future<void> Function(BookModel book) onSubmit;

  const BookFormDialog({
    super.key,
    this.initialBook,
    required this.onSubmit,
  });

  @override
  State<BookFormDialog> createState() => _BookFormDialogState();
}

class _BookFormDialogState extends State<BookFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _isbnController;
  late final TextEditingController _quantityController;
  late final TextEditingController _imageController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final book = widget.initialBook;
    _titleController = TextEditingController(text: book?.title ?? '');
    _authorController = TextEditingController(text: book?.author ?? '');
    _isbnController = TextEditingController(text: book?.isbn ?? '');
    _quantityController = TextEditingController(text: book?.quantity.toString() ?? '1');
    _imageController = TextEditingController(text: book?.imagePath ?? 'assets/images/image1.jpg');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _isbnController.dispose();
    _quantityController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final model = BookModel(
        id: widget.initialBook?.id ?? '',
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        isbn: _isbnController.text.trim(),
        quantity: int.parse(_quantityController.text.trim()),
        isIssued: widget.initialBook?.isIssued ?? false,
        imagePath: _imageController.text.trim(),
        createdAt: widget.initialBook?.createdAt ?? DateTime.now(),
      );
      await widget.onSubmit(model);
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialBook == null ? 'Add Book' : 'Edit Book'),
      content: SizedBox(
        width: 450,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Title is required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _authorController,
                  decoration: const InputDecoration(labelText: 'Author'),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Author is required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _isbnController,
                  decoration: const InputDecoration(labelText: 'ISBN'),
                  validator: (value) => value == null || value.trim().length < 6 ? 'ISBN must be at least 6 characters' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantity'),
                  validator: (value) {
                    final quantity = int.tryParse(value ?? '');
                    if (quantity == null || quantity < 1) return 'Enter a valid quantity';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _imageController.text,
                  decoration: const InputDecoration(labelText: 'Book Image'),
                  items: const [
                    DropdownMenuItem(value: 'assets/images/image1.jpg', child: Text('image1.jpg')),
                    DropdownMenuItem(value: 'assets/images/image2.jpg', child: Text('image2.jpg')),
                  ],
                  onChanged: (value) {
                    if (value != null) _imageController.text = value;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(_saving ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }
}
