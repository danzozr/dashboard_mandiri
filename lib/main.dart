import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kartu Mahasiswa',
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const MahasiswaCardPage(),
    );
  }
}

class MahasiswaCardPage extends StatefulWidget {
  const MahasiswaCardPage({super.key});

  @override
  State<MahasiswaCardPage> createState() => _MahasiswaCardPageState();
}

class _MahasiswaCardPageState extends State<MahasiswaCardPage> {
  File? _fotoFile;
  Uint8List? _fotoBytes;
  final ImagePicker _picker = ImagePicker();

  final String nama = "Eva Amara Celeste";
  final String nim = "2304123456";
  final String prodi = "Teknik Informatika";

  final String fotoDefault =
      "https://cdn0-production-images-kly.akamaized.net/9XcsVfFrpB0MuO2wi0N3wzGL8Js=/2560x1440/smart/filters:quality(75):strip_icc()/kly-media-production/medias/2810183/original/082860300_1558326256-IMG_20190520_114009.jpg";

  Future<void> _ambilFoto() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _fotoBytes = bytes;
          _fotoFile = null;
        });
      } else {
        setState(() {
          _fotoFile = File(pickedFile.path);
          _fotoBytes = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider avatarImage;

    if (_fotoBytes != null) {
      avatarImage = MemoryImage(_fotoBytes!);
    } else if (_fotoFile != null) {
      avatarImage = FileImage(_fotoFile!);
    } else {
      avatarImage = NetworkImage(fotoDefault);
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.teal[400],
        title: const Text(
          "Data Mahasiswa",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: Card(
          elevation: 4,
          color: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: _ambilFoto,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(radius: 48, backgroundImage: avatarImage),
                      Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(6.0),
                          child: Icon(Icons.camera_alt, color: Colors.teal),
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  nama,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text("NIM: $nim",
                    style: TextStyle(color: Colors.grey[700], fontSize: 16)),
                Text("Program Studi: $prodi",
                    style: TextStyle(color: Colors.grey[700], fontSize: 16)),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailPage(
                          nama: nama,
                          nim: nim,
                          prodi: prodi,
                          fotoFile: _fotoFile,
                          fotoBytes: _fotoBytes,
                          fotoUrl: fotoDefault,
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: Colors.teal[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      child: Text(
                        'Lihat Detail',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  final String nama;
  final String nim;
  final String prodi;
  final File? fotoFile;
  final Uint8List? fotoBytes;
  final String fotoUrl;

  const DetailPage({
    super.key,
    required this.nama,
    required this.nim,
    required this.prodi,
    this.fotoFile,
    this.fotoBytes,
    required this.fotoUrl,
  });

  @override
  Widget build(BuildContext context) {
    ImageProvider imageProvider;
    if (fotoBytes != null) {
      imageProvider = MemoryImage(fotoBytes!);
    } else if (fotoFile != null) {
      imageProvider = FileImage(fotoFile!);
    } else {
      imageProvider = NetworkImage(fotoUrl);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Mahasiswa"),
        backgroundColor: Colors.teal[400],
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Card(
          elevation: 4,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(radius: 60, backgroundImage: imageProvider),
                const SizedBox(height: 16),
                Text(
                  nama,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text("NIM: $nim",
                    style: TextStyle(color: Colors.grey[700], fontSize: 18)),
                Text("Program Studi: $prodi",
                    style: TextStyle(color: Colors.grey[700], fontSize: 18)),
                const SizedBox(height: 20),
                const Divider(thickness: 1.2),
                const SizedBox(height: 10),
                const Text(
                  "Keterangan:",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Eva suka banget comly, nggak suka belajar, dan suka main Toktok 💕",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.4,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
