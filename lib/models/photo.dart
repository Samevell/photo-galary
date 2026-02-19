class Photo {
  final String id;
  final String imageUrl;
  final String author;
  final bool isLocal;

  Photo({
    required this.id,
    required this.imageUrl,
    required this.author,
    this.isLocal = false,
  });
}
