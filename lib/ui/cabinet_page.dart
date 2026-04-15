import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

import 'package:flutter/cupertino.dart';

class CabinetPage extends StatefulWidget {
  const CabinetPage({super.key});

  @override
  _CabinetPageState createState() => _CabinetPageState();
}

class _CabinetPageState extends State<CabinetPage> {
  FirebaseAuth auth = FirebaseAuth.instance;

  User? get currentUser => auth.currentUser;

  double uploadProgress = 0;
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  Future<void> uploadFile(String type) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: type == 'pdf' ? ['pdf'] : ['docx', 'doc'],
    );

    if (result != null) {
      File file = File(result.files.single.path!);
      String fileName = result.files.single.name;

      var ref = FirebaseStorage.instance.ref().child(
        '$type/${DateTime.now().millisecondsSinceEpoch}',
      );

      UploadTask uploadTask = ref.putFile(file);
      uploadTask.snapshotEvents.listen((event) {
        setState(() {
          uploadProgress = event.bytesTransferred / event.totalBytes;
        });
      });
      var sanpshot = await uploadTask;
      String url = await snapsh

  @override
  Widget build(BuildContext context) {
    // Вставьте ваш UI код здесь
    return Container();
  }
}