import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../state/reader_state.dart';
import '../widgets/reader_controls.dart';

class ReaderScreen extends StatefulWidget {
  final Book book;

  const ReaderScreen({super.key, required this.book});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late PageController _pageController;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    final state = context.read<ReaderState>();
    _pageController = PageController(initialPage: state.currentPageIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReaderState>(
      builder: (context, state, child) {
        final isDark = state.isDarkMode;
        final bgColor = isDark ? Colors.black : Colors.white;
        final textColor = isDark ? Colors.white : Colors.black;

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: bgColor,
            foregroundColor: textColor,
            title: Text(widget.book.title),
          ),
          body: Column(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _toggleControls,
                  child: state.loadingBook
                      ? const Center(child: CircularProgressIndicator())
                      : PageView.builder(
                          controller: _pageController,
                          itemCount: state.pages.length,
                          onPageChanged: (index) {
                            state.goToPage(index);
                          },
                          itemBuilder: (context, index) {
                            return SingleChildScrollView(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                state.pages[index],
                                style: TextStyle(
                                  fontSize: state.fontSize,
                                  height: 1.5,
                                  color: textColor,
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
              // Bọc thanh điều khiển trong SafeArea để tránh overflow với gesture bar
              SafeArea(
                top: false,
                child: ReaderControls(
                  isVisible: _showControls,
                  isDarkMode: state.isDarkMode,
                  fontSize: state.fontSize,
                  currentPage: state.currentPageIndex,
                  totalPages: state.pages.length,
                  onDarkModeChanged: (value) {
                    state.toggleDarkMode(value);
                  },
                  onFontSizeChanged: (value) {
                    state.changeFontSize(value);
                  },
                  onPrev: () {
                    state.previousPage();
                    _pageController.previousPage(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                    );
                  },
                  onNext: () {
                    state.nextPage();
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
