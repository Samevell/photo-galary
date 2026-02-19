import 'dart:io';
import 'package:flutter/material.dart';
import '../models/photo.dart';
import '../services/api_photo_service.dart';
import '../services/local_photo_service.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final _api = ApiPhotoService();
  final _local = LocalPhotoService();

  List<Photo> _photos = [];
  final Set<Photo> _selectedPhotos = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final apiPhotos = await _api.fetchPhotos();
      setState(() => _photos = apiPhotos);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _addPhoto() async {
    final photo = await _local.pickAndSavePhoto();
    if (photo != null) {
      setState(() => _photos.insert(0, photo));
    }
  }

  Future<void> _deleteSelected() async {
    if (_selectedPhotos.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить фото?'),
        content: Text(
          'Вы действительно хотите удалить ${_selectedPhotos.length} фото?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    for (final photo in _selectedPhotos) {
      if (photo.isLocal) {
        await _local.deletePhoto(photo);
      }
      _photos.remove(photo);
    }

    setState(() => _selectedPhotos.clear());
  }

  void _toggleSelection(Photo photo) {
    setState(() {
      _selectedPhotos.contains(photo)
          ? _selectedPhotos.remove(photo)
          : _selectedPhotos.add(photo);
    });
  }

  void _openFullScreen(int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullScreenGallery(
          photos: _photos,
          initialIndex: index,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Gallery'),
        centerTitle: true,
        actions: _selectedPhotos.isNotEmpty
            ? [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _deleteSelected,
          ),
        ]
            : null,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addPhoto,
        child: const Icon(Icons.add_a_photo),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate:
        const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: _photos.length,
        itemBuilder: (_, i) {
          final p = _photos[i];
          final isSelected = _selectedPhotos.contains(p);

          final image = p.isLocal
              ? Image.file(File(p.imageUrl), fit: BoxFit.cover)
              : Image.network(p.imageUrl, fit: BoxFit.cover);

          return GestureDetector(
            onTap: () =>
            _selectedPhotos.isNotEmpty ? _toggleSelection(p) : _openFullScreen(i),
            onLongPress: () => _toggleSelection(p),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: image,
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    color: Colors.black54,
                    child: Text(
                      p.author,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black38,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class FullScreenGallery extends StatefulWidget {
  final List<Photo> photos;
  final int initialIndex;

  const FullScreenGallery({
    super.key,
    required this.photos,
    required this.initialIndex,
  });

  @override
  State<FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<FullScreenGallery> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.photos.length,
        itemBuilder: (_, index) {
          final photo = widget.photos[index];

          final image = photo.isLocal
              ? Image.file(File(photo.imageUrl))
              : Image.network(photo.imageUrl);

          return InteractiveViewer(
            minScale: 1,
            maxScale: 5,
            child: Center(child: image),
          );
        },
      ),
    );
  }
}
