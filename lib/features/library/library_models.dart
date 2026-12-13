import '../../data/models/localized.dart';

class LibCategory {
  const LibCategory({required this.id, required this.name, this.books = 0});
  final String id;
  final LocalizedText name;
  final int books;
  factory LibCategory.fromJson(Map j) => LibCategory(id: j['id'] as String, name: LocalizedText.fromJson(j['name']), books: (j['books'] as num?)?.toInt() ?? 0);
}

class Book {
  const Book({required this.id, required this.title, this.author, this.description, this.pageCount, this.fileSize, this.coverUrl, this.attribution, this.license, this.pdfUrl, this.downloadUrl, this.version});
  final String id;
  final LocalizedText title;
  final LocalizedText? description;
  final String? author, coverUrl, attribution, license, pdfUrl, downloadUrl;
  final int? pageCount, fileSize, version;
  factory Book.fromJson(Map j) => Book(
        id: j['id'] as String,
        title: LocalizedText.fromJson(j['title']),
        author: j['author'] as String?,
        description: LocalizedText.maybe(j['description']),
        pageCount: (j['pageCount'] as num?)?.toInt(),
        fileSize: (j['fileSize'] as num?)?.toInt(),
        coverUrl: j['coverUrl'] as String?,
        attribution: j['attribution'] as String? ?? j['sourceName'] as String?,
        license: j['license'] as String?,
        pdfUrl: j['pdfUrl'] as String?,
        downloadUrl: j['downloadUrl'] as String?,
        version: (j['version'] as num?)?.toInt(),
      );
}

/// A downloaded book kept for offline reading.
class OfflineBook {
  const OfflineBook({required this.id, required this.title, required this.size, this.pageCount, this.version});
  final String id;
  final LocalizedText title;
  final int size;
  final int? pageCount, version;
  Map<String, dynamic> toJson() => {'id': id, 'title': title.values, 'size': size, 'pageCount': pageCount, 'version': version};
  factory OfflineBook.fromJson(Map j) =>
      OfflineBook(id: j['id'] as String, title: LocalizedText.fromJson(j['title']), size: (j['size'] as num).toInt(), pageCount: (j['pageCount'] as num?)?.toInt(), version: (j['version'] as num?)?.toInt());
}

int clampPage(int page, int total) => page < 1 ? 1 : (total > 0 && page > total ? total : page);

String fileSizeLabel(int? bytes) {
  if (bytes == null || bytes <= 0) return '';
  return bytes < 1024 * 1024 ? '${(bytes / 1024).round().clamp(1, 1023)} KB' : '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
}

/// A book's live bookmarks from the sync mirror, by page.
List<Map<String, dynamic>> bookmarksFor(List<Map<String, dynamic>> rows, String bookId) =>
    [for (final r in rows) if (r['bookId'] == bookId && r['deleted'] != true) r]..sort((a, b) => (a['page'] as num).compareTo(b['page'] as num));
