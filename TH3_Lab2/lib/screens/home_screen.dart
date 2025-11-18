import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/reader_state.dart';
import '../widgets/book_card.dart';
import 'reader_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loadedOnce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadedOnce) {
      _loadedOnce = true;
      // Đợi build xong frame đầu tiên rồi mới gọi loadBooks()
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<ReaderState>().loadBooks();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReaderState>(
      builder: (context, state, child) {
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                pinned: true,
                expandedHeight: 120,
                flexibleSpace: const FlexibleSpaceBar(
                  title: Text('Thư viện Sách điện tử'),
                ),
              ),
              if (state.loadingBooks)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state.booksError != null)
                SliverFillRemaining(
                  child: Center(child: Text(state.booksError!)),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final book = state.books[index];
                    return BookCard(
                      book: book,
                      onTap: () async {
                        await state.openBook(book);
                        if (!mounted) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(book: book),
                          ),
                        );
                      },
                    );
                  }, childCount: state.books.length),
                ),
            ],
          ),
        );
      },
    );
  }
}
