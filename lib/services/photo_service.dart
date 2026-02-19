import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/photo.dart';

class PhotoService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  Future<List<Photo>> fetchPhotos() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/photos?_limit=20'),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'HTTP ${response.statusCode}: ${response.body}',
      );
    }

    final List data = jsonDecode(response.body);

    return data.map((json) {

      return Photo(
        id: json['id'].toString(),
        author: 'User ${json['albumId']}',
        imageUrl: json['thumbnailUrl'],
      );
    }).toList();
  }
}