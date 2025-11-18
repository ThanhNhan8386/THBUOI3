class ReadingSettings {
  final String bookId;
  final int lastPage;
  final double fontSize;
  final bool isDarkMode;

  ReadingSettings({
    required this.bookId,
    required this.lastPage,
    required this.fontSize,
    required this.isDarkMode,
  });

  ReadingSettings copyWith({
    int? lastPage,
    double? fontSize,
    bool? isDarkMode,
  }) {
    return ReadingSettings(
      bookId: bookId,
      lastPage: lastPage ?? this.lastPage,
      fontSize: fontSize ?? this.fontSize,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookId': bookId,
      'lastPage': lastPage,
      'fontSize': fontSize,
      'isDarkMode': isDarkMode ? 1 : 0,
    };
  }

  factory ReadingSettings.fromMap(Map<String, dynamic> map) {
    return ReadingSettings(
      bookId: map['bookId'] as String,
      lastPage: map['lastPage'] as int,
      fontSize: (map['fontSize'] as num).toDouble(),
      isDarkMode: (map['isDarkMode'] as int) == 1,
    );
  }

  static ReadingSettings defaultFor(String bookId) {
    return ReadingSettings(
      bookId: bookId,
      lastPage: 0,
      fontSize: 18,
      isDarkMode: false,
    );
  }
}
