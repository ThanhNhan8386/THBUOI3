import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/book.dart';

class ApiService {
  static const String _apiUrl = 'https://api.itbook.store/1.0/new';

  // 4 file nội dung khác nhau
  static const List<String> _assetPaths = [
    'assets/books/book1.txt',
    'assets/books/book2.txt',
    'assets/books/book3.txt',
    'assets/books/book4.txt',
  ];

  Future<List<Book>> fetchBooks() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final List booksJson = data['books'] as List;

        final List<Book> books = [];
        final int count = booksJson.length < _assetPaths.length
            ? booksJson.length
            : _assetPaths.length;

        // Map book API -> file nội dung tương ứng
        for (int i = 0; i < count; i++) {
          final item = booksJson[i] as Map<String, dynamic>;
          books.add(
            Book(
              id: item['isbn13'] as String? ?? 'id_$i',
              title: item['title'] as String? ?? 'Sách mẫu ${i + 1}',
              author: item['subtitle'] as String? ?? 'Tác giả ${i + 1}',
              description:
                  item['subtitle'] as String? ??
                  'Mô tả ngắn về cuốn sách ${i + 1}.',
              coverUrl: item['image'] as String? ?? '',
              assetPath: _assetPaths[i], // <--- Mỗi sách 1 file khác nhau
            ),
          );
        }

        if (books.isNotEmpty) {
          return books;
        }
      }
    } catch (_) {
      // Nếu API lỗi thì dùng dữ liệu local bên dưới
    }

    // Fallback: 4 sách local, mỗi sách 1 file khác
    return [
      Book(
        id: 'local_1',
        title: 'Lập trình Flutter cơ bản',
        author: 'Nguyễn An',
        description: 'Giới thiệu Flutter và cách xây dựng ứng dụng đầu tiên.',
        coverUrl: '',
        assetPath: _assetPaths[0],
      ),
      Book(
        id: 'local_2',
        title: 'Nhập môn Phân tích dữ liệu',
        author: 'Lê Bình',
        description: 'Các khái niệm cơ bản về phân tích và xử lý dữ liệu.',
        coverUrl: '',
        assetPath: _assetPaths[1],
      ),
      Book(
        id: 'local_3',
        title: 'Thiết kế UI/UX cho Mobile',
        author: 'Trần Chi',
        description: 'Nguyên tắc và thực hành thiết kế giao diện người dùng.',
        coverUrl: '',
        assetPath: _assetPaths[2],
      ),
      Book(
        id: 'local_4',
        title: 'Kỹ năng mềm cho lập trình viên',
        author: 'Phạm Duy',
        description:
            'Giao tiếp, làm việc nhóm và quản lý thời gian cho developer.',
        coverUrl: '',
        assetPath: _assetPaths[3],
      ),
    ];
  }
}
