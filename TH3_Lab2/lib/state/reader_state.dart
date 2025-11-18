import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/book.dart';
import '../models/reading_settings.dart';
import '../services/api_service.dart';
import '../services/settings_database.dart';

class ReaderState extends ChangeNotifier {
  final ApiService apiService;
  final SettingsDatabase db;

  ReaderState({required this.apiService, required this.db});

  // Danh sách sách từ API
  List<Book> books = [];
  bool loadingBooks = false;
  String? booksError;

  // Đọc sách
  Book? currentBook;
  List<String> pages = [];
  int currentPageIndex = 0;

  // Cài đặt
  double fontSize = 18;
  bool isDarkMode = false;

  bool loadingBook = false;

  Future<void> loadBooks() async {
    if (loadingBooks) return;
    loadingBooks = true;
    booksError = null;
    notifyListeners();

    try {
      books = await apiService.fetchBooks();
    } catch (e) {
      booksError = 'Lỗi tải danh sách sách: $e';
    } finally {
      loadingBooks = false;
      notifyListeners();
    }
  }

  Future<void> openBook(Book book) async {
    loadingBook = true;
    currentBook = book;
    pages = [];
    notifyListeners();

    try {
      // 1. Đọc nội dung file từ assets
      final text = await rootBundle.loadString(book.assetPath);

      // 2. Chia nội dung thành các trang
      pages = _paginate(text);

      // 3. Lấy cài đặt đã lưu
      final settings = await db.getSettings(book.id);

      fontSize = settings.fontSize;
      isDarkMode = settings.isDarkMode;
      currentPageIndex = settings.lastPage.clamp(0, max(0, pages.length - 1));

      notifyListeners();
    } catch (e) {
      // Nếu lỗi, vẫn cho pages = [text đầy đủ]
      pages = ['Lỗi đọc file: $e'];
    } finally {
      loadingBook = false;
      notifyListeners();
    }
  }

  List<String> _paginate(String text, {int pageLength = 900}) {
    final List<String> result = [];
    final clean = text.replaceAll('\r\n', '\n');

    int index = 0;
    while (index < clean.length) {
      final end = (index + pageLength).clamp(0, clean.length);
      result.add(clean.substring(index, end));
      index = end;
    }

    if (result.isEmpty) {
      result.add(clean);
    }
    return result;
  }

  Future<void> goToPage(int index) async {
    if (currentBook == null) return;
    if (index < 0 || index >= pages.length) return;

    currentPageIndex = index;
    notifyListeners();

    await _saveSettings();
  }

  Future<void> nextPage() async {
    await goToPage(currentPageIndex + 1);
  }

  Future<void> previousPage() async {
    await goToPage(currentPageIndex - 1);
  }

  Future<void> changeFontSize(double size) async {
    fontSize = size;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> toggleDarkMode(bool value) async {
    isDarkMode = value;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> _saveSettings() async {
    if (currentBook == null) return;
    final settings = ReadingSettings(
      bookId: currentBook!.id,
      lastPage: currentPageIndex,
      fontSize: fontSize,
      isDarkMode: isDarkMode,
    );
    await db.saveSettings(settings);
  }
}
