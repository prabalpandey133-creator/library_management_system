import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/book_model.dart';
import '../../routes/app_routes.dart';
import '../../services/api_service.dart';
import '../../services/firebase_service.dart';
import '../../widgets/book_card.dart';
import '../../widgets/book_form_dialog.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _openBookDialog(BuildContext context, {BookModel? book}) async {
    final api = context.read<ApiService>();
    await showDialog<void>(
      context: context,
      builder: (_) => BookFormDialog(
        initialBook: book,
        onSubmit: (item) async {
          if (book == null) {
            await api.addBook(item);
          } else {
            await api.updateBook(item.copyWith(id: book.id));
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<FirebaseService>();
    final api = context.watch<ApiService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Library Dashboard'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(auth.currentUser?.email ?? ''),
            ),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              await auth.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
              }
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openBookDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Book'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: 'Cloud Sync',
                    subtitle: 'Firestore connected',
                    icon: Icons.cloud_done_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryCard(
                    title: 'Auth Mode',
                    subtitle: 'Firebase + Google',
                    icon: Icons.verified_user_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryCard(
                    title: 'Status',
                    subtitle: api.isLoading ? 'Saving changes...' : 'Ready',
                    icon: api.isLoading ? Icons.sync : Icons.check_circle,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<BookModel>>(
              stream: context.read<ApiService>().streamBooks(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final books = snapshot.data ?? [];
                if (books.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.menu_book_rounded, size: 62),
                        const SizedBox(height: 10),
                        Text('No Books Available', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 6),
                        const Text('Add your first book to Firestore from the dashboard.'),
                      ],
                    ),
                  );
                }

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    int crossAxisCount = 1;
                    if (width >= 1200) {
                      crossAxisCount = 3;
                    } else if (width >= 700) {
                      crossAxisCount = 2;
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: width >= 700 ? 1.1 : 0.78,
                      ),
                      itemCount: books.length,
                      itemBuilder: (context, index) {
                        final book = books[index];
                        return BookCard(
                          book: book,
                          onEdit: () => _openBookDialog(context, book: book),
                          onDelete: () => context.read<ApiService>().deleteBook(book.id),
                          onToggleStatus: () => context.read<ApiService>().toggleIssueStatus(book),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              child: Icon(icon),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(subtitle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
