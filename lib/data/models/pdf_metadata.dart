class PDFMetadata {
  final String path;
  final String fileName;
  final int pageCount;
  final DateTime createdAt;

  PDFMetadata({
    required this.path,
    required this.fileName,
    required this.pageCount,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'path': path,
    'fileName': fileName,
    'pageCount': pageCount,
    'createdAt': createdAt.toIso8601String(),
  };

  factory PDFMetadata.fromJson(Map<String, dynamic> json) {
    return PDFMetadata(
      path: json['path'],
      fileName: json['fileName'],
      pageCount: json['pageCount'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
