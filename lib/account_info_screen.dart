import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../services/user_service.dart';

class AccountInfoScreen extends StatefulWidget {
  const AccountInfoScreen({super.key});

  @override
  State<AccountInfoScreen> createState() => _AccountInfoScreenState();
}

class _AccountInfoScreenState extends State<AccountInfoScreen> {
  final UserService _userService = UserService();
  final _nameController = TextEditingController();

  File? _selectedImage;
  String? _currentAvatarUrl;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final data = await _userService.getUserData();
    if (data != null) {
      _nameController.text = data["name"] ?? "";
      _currentAvatarUrl = data["photoUrl"];
    }
    setState(() => _loading = false);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<String?> _uploadImage(File image) async {
    final storageRef = FirebaseStorage.instance.ref().child(
      "avatars/${DateTime.now().millisecondsSinceEpoch}.jpg",
    );

    await storageRef.putFile(image);
    return await storageRef.getDownloadURL();
  }

  Future<void> _saveChanges() async {
    setState(() => _saving = true);

    String? photoUrl = _currentAvatarUrl;

    if (_selectedImage != null) {
      photoUrl = await _uploadImage(_selectedImage!);
    }

    await _userService.updateUserData(
      name: _nameController.text.trim(),
      photoUrl: photoUrl,
    );

    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cập nhật thông tin thành công")),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Thông tin tài khoản")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Avatar
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 50,
                backgroundImage: _selectedImage != null
                    ? FileImage(_selectedImage!)
                    : (_currentAvatarUrl != null
                              ? NetworkImage(_currentAvatarUrl!)
                              : const AssetImage(
                                  "assets/images/default_avatar.png",
                                ))
                          as ImageProvider,
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blue,
                    ),
                    child: const Icon(Icons.camera_alt, color: Colors.white),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Nickname
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Nickname",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            // Save button
            ElevatedButton(
              onPressed: _saving ? null : _saveChanges,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: _saving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Lưu thay đổi"),
            ),
          ],
        ),
      ),
    );
  }
}
