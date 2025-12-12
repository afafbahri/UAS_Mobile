class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  final String description;
  final String thumbnail;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.thumbnail,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    final volumeInfo = json['volumeInfo'] ?? {};

    return Book(
      id: json['id'] ?? '',
      title: volumeInfo['title'] ?? 'No Title',
      author: (volumeInfo['authors'] != null && volumeInfo['authors'].isNotEmpty)
          ? volumeInfo['authors'][0]
          : 'Unknown Author',
      category: (volumeInfo['categories'] != null &&
          volumeInfo['categories'].isNotEmpty)
          ? volumeInfo['categories'][0]
          : 'Uncategorized',
      description: volumeInfo['description'] ?? 'No Description Available.',
      thumbnail: (volumeInfo['imageLinks'] != null &&
          volumeInfo['imageLinks']['thumbnail'] != null)
          ? volumeInfo['imageLinks']['thumbnail']
          : 'https://via.placeholder.com/150x200.png?text=No+Image',
    );
  }
}
