import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/photo.dart';

class ApiPhotoService {
  static const _url =
      'https://jsonplaceholder.typicode.com/photos?_limit=20';

  Future<List<Photo>> fetchPhotos() async {
    final response = await http.get(Uri.parse(_url));

    if (response.statusCode != 200) {
      throw Exception('API error: ${response.statusCode}');
    }

    final List data = jsonDecode(response.body);

    return data.map((e) {
      final id = e['id'];

      return Photo(
        id: id.toString(),
        imageUrl: 'https://picsum.photos/id/$id/300/300',
        author: 'Album ${e['albumId']}',
      );
    }).toList();
  }
}
