import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';

class UploadScenarioPage extends StatefulWidget {
  const UploadScenarioPage({super.key});

  @override
  State<UploadScenarioPage> createState() => _UploadScenarioPageState();
}

class _UploadScenarioPageState extends State<UploadScenarioPage> {
  final _priceController = TextEditingController();

  File? _selectedFile;
  String? _selectedFileName;
  String? _fileType;
  bool _isUploading = false;
  double _uploadProgress = 0;

  static const _darkBg = Color(0xFF1A1A2E);
  static const _cardBg = Color(0xFF16213E);
  static const _accent = Color(0xFFE94560);
  static const _purple = Color(0xFF9B59B6);
  static const _teal = Color(0xFF4ECDC4);

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );
    if (result != null && result.files.single.path != null) {
      final ext = result.files.single.extension?.toLowerCase() ?? '';
      setState(() {
        _selectedFile = File(result.files.single.path!);
        _selectedFileName = result.files.single.name;
        _fileType = ext == 'pdf' ? 'pdf' : 'word';
      });
    }
  }

  Future<void> _upload() async {
    if (_selectedFile == null) {
      _snack("Выберите файл (PDF или Word)");
      return;
    }
    final price = int.tryParse(_priceController.text.trim()) ?? 0;
    if (price < 0) {
      _snack("Цена не может быть отрицательной");
      return;
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final userProvider = context.read<UserProvider>();
    final authorName = userProvider.userData?.nickname ?? 'Аноним';
    final authorAvatar = userProvider.userData?.avatar ?? '';
    final title = _selectedFileName ?? 'Без названия';

    setState(() {
      _isUploading = true;
      _uploadProgress = 0;
    });

    try {
      final storagePath =
          'scenarios/${DateTime.now().millisecondsSinceEpoch}_$_selectedFileName';
      final ref = FirebaseStorage.instance.ref().child(storagePath);
      final uploadTask = ref.putFile(_selectedFile!);

      uploadTask.snapshotEvents.listen((event) {
        if (mounted && event.totalBytes > 0) {
          setState(() {
            _uploadProgress = event.bytesTransferred / event.totalBytes;
          });
        }
      });

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      await FirebaseFirestore.instance.collection('scenarios').add({
        'title': title,
        'description': '',
        'price': price,
        'fileType': _fileType,
        'downloadUrl': downloadUrl,
        'fileName': _selectedFileName,
        'uid': uid,
        'authorName': authorName,
        'authorAvatar': authorAvatar,
        'timestamp': FieldValue.serverTimestamp(),
        'buyers': [],
      });

      if (mounted) {
        _snack("Сценарий успешно загружен!");
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) _snack("Ошибка: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: _accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkBg,
      appBar: AppBar(
        backgroundColor: _purple,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Upload Scenario",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),

            // ── File picker ────────────────────────────────────────────────
            GestureDetector(
              onTap: _isUploading ? null : _pickFile,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 36),
                decoration: BoxDecoration(
                  color: _selectedFile != null ? _cardBg : const Color(0xFF22223A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _selectedFile != null ? _purple : Colors.white24,
                    width: _selectedFile != null ? 2 : 1,
                  ),
                ),
                child: _selectedFile == null
                    ? Column(
                        children: [
                          const Icon(Icons.cloud_upload_rounded,
                              size: 54, color: Colors.white38),
                          const SizedBox(height: 14),
                          const Text(
                            "Tap to select PDF or Word file",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "Supported: PDF, DOC, DOCX",
                            style: TextStyle(color: Colors.white38, fontSize: 12),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          Icon(
                            _fileType == 'pdf'
                                ? Icons.picture_as_pdf_rounded
                                : Icons.description_rounded,
                            size: 54,
                            color: _fileType == 'pdf' ? _accent : _purple,
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              _selectedFileName ?? '',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _fileType?.toUpperCase() ?? '',
                            style: TextStyle(
                              color: _fileType == 'pdf' ? _accent : _purple,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: _pickFile,
                            icon: const Icon(Icons.swap_horiz_rounded,
                                color: Colors.white54, size: 16),
                            label: const Text(
                              "Выбрать другой файл",
                              style:
                                  TextStyle(color: Colors.white54, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            // ── Upload progress ────────────────────────────────────────────
            if (_isUploading) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: _uploadProgress,
                  backgroundColor: _cardBg,
                  valueColor: const AlwaysStoppedAnimation<Color>(_purple),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Загрузка: ${(_uploadProgress * 100).toInt()}%",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],

            const SizedBox(height: 20),

            // ── Price field ────────────────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white12),
              ),
              child: TextField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: const InputDecoration(
                  hintText: "Price (Ricoins)",
                  hintStyle: TextStyle(color: Colors.white24),
                  prefixIcon: Icon(Icons.monetization_on_rounded,
                      color: _teal, size: 22),
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // ── Upload button ──────────────────────────────────────────────
            ElevatedButton.icon(
              onPressed: _isUploading ? null : _upload,
              style: ElevatedButton.styleFrom(
                backgroundColor: _purple,
                disabledBackgroundColor: Colors.white12,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
              ),
              icon: _isUploading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.upload_rounded, color: Colors.white),
              label: Text(
                _isUploading ? "Загрузка..." : "Upload Scenario",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
