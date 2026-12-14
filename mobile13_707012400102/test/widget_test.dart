import 'package:flutter_test/flutter_test.dart';
import 'package:mobile13/config/api_config.dart';
import 'package:mobile13/models/post.dart';
import 'package:mobile13/models/user.dart';

void main() {
  test('ApiConfig uses Android emulator host 10.0.2.2', () {
    expect(ApiConfig.baseUrl, 'http://10.0.2.2:8000/api');
  });

  test('User serializes fromJson, toMap, and fromMap', () {
    final user = User.fromJson({
      'id': '1',
      'name': 'Budi Santoso',
      'email': 'budi@example.com',
    });

    expect(user.id, 1);
    expect(user.name, 'Budi Santoso');
    expect(user.email, 'budi@example.com');

    final fromDb = User.fromMap(user.toMap());
    expect(fromDb.id, 1);
    expect(fromDb.name, 'Budi Santoso');
    expect(fromDb.email, 'budi@example.com');
  });

  test('Post serializes fromJson, toMap, and fromMap', () {
    final post = Post.fromJson({
      'id': 10,
      'user_id': 2,
      'title': 'Judul Uji',
      'content': 'Isi artikel uji',
      'file_name': 'gambar.png',
      'file_url': 'http://10.0.2.2:8000/api/posts/10/file',
      'created_at': '2026-12-03T10:00:00.000000Z',
      'updated_at': '2026-12-03T10:00:00.000000Z',
    });

    expect(post.id, 10);
    expect(post.userId, 2);
    expect(post.hasFile, isTrue);
    expect(post.hasImage, isTrue);

    final fromDb = Post.fromMap(post.toMap());
    expect(fromDb.id, 10);
    expect(fromDb.userId, 2);
    expect(fromDb.title, 'Judul Uji');
    expect(fromDb.fileName, 'gambar.png');
  });
}
