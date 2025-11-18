import 'package:flutter/material.dart';

class ReaderControls extends StatefulWidget {
  final bool isVisible;
  final bool isDarkMode;
  final double fontSize;
  final int currentPage;
  final int totalPages;
  final ValueChanged<bool> onDarkModeChanged;
  final ValueChanged<double> onFontSizeChanged;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const ReaderControls({
    super.key,
    required this.isVisible,
    required this.isDarkMode,
    required this.fontSize,
    required this.currentPage,
    required this.totalPages,
    required this.onDarkModeChanged,
    required this.onFontSizeChanged,
    required this.onPrev,
    required this.onNext,
  });

  @override
  State<ReaderControls> createState() => _ReaderControlsState();
}

class _ReaderControlsState extends State<ReaderControls> {
  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: widget.isVisible
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Row 1: Dark mode
                  Row(
                    children: [
                      const Icon(Icons.nights_stay, color: Colors.white),
                      const SizedBox(width: 8),
                      const Text(
                        'Chế độ tối',
                        style: TextStyle(color: Colors.white),
                      ),
                      const Spacer(),
                      Switch(
                        value: widget.isDarkMode,
                        onChanged: widget.onDarkModeChanged,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Row 2: Font size
                  Row(
                    children: [
                      const Icon(Icons.text_fields, color: Colors.white),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Slider(
                          min: 14,
                          max: 28,
                          value: widget.fontSize,
                          onChanged: widget.onFontSizeChanged,
                        ),
                      ),
                      Text(
                        widget.fontSize.toStringAsFixed(0),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Row 3: Page + prev/next
                  Row(
                    children: [
                      Text(
                        'Trang ${widget.currentPage + 1} / ${widget.totalPages}',
                        style: const TextStyle(color: Colors.white),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: widget.onPrev,
                        icon: const Icon(
                          Icons.chevron_left,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        onPressed: widget.onNext,
                        icon: const Icon(
                          Icons.chevron_right,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
