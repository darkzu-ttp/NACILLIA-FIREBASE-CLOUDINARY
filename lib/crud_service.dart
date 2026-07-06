import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class PickedImage {
  final String file;
  final String url;
  PickedImage({required this.file, required this.url});
}

class CrudService {
  final CollectionReference items =
      FirebaseFirestore.instance.collection('items');

  static const String _cloudName = 'ub5kphzc';
  static const String _uploadPreset = 'flutter_notes preset';

  final ImagePicker _picker = ImagePicker();

  Future<PickedImage?> pickImageForAddItem() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (pickedFile == null) return null;

      final String filePath = pickedFile.path;
      final Uint8List bytes = await pickedFile.readAsBytes();
      final String fileName = pickedFile.name;

      // Upload via multipart HTTP — works on Android & iOS
      final uri = Uri.parse(
          'https://api.cloudinary.com/v1_1/$_cloudName/image/upload');

      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = _uploadPreset
        ..files.add(http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: fileName,
        ));

      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      print('Cloudinary status: ${streamedResponse.statusCode}');
      print('Cloudinary response: $responseBody');

      if (streamedResponse.statusCode == 200) {
        final json = jsonDecode(responseBody) as Map<String, dynamic>;
        final secureUrl = json['secure_url'] as String?;
        if (secureUrl != null) {
          print('Upload success: $secureUrl');
          return PickedImage(file: filePath, url: secureUrl);
        }
      }
      return null;
    } catch (e, stack) {
      print('Upload error: $e');
      print('Stack: $stack');
      return null;
    }
  }

  // CREATE
  Future<void> addItemWithImage(
      String name, int quantity, String? imageUrl) async {
    await items.add({
      'name': name,
      'quantity': quantity,
      'image_url': imageUrl ?? '',
      'createdAt': Timestamp.now(),
    });
  }

  // READ
  Stream<QuerySnapshot> getItems() {
    return items.orderBy('createdAt', descending: true).snapshots();
  }

  // UPDATE
  Future<void> updateItem(String id, String name, int quantity) {
    return items.doc(id).update({
      'name': name,
      'quantity': quantity,
    });
  }

  // DELETE
  Future<void> deleteItem(String id) {
    return items.doc(id).delete();
  }
}
