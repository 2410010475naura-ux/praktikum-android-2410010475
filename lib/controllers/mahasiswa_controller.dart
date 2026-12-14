import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../models/mahasiswa.dart';

class MahasiswaController extends GetxController {
  var mahasiswaList = <Mahasiswa>[].obs;

  // Untuk emulator Android Studio, gunakan 10.0.2.2 (bukan localhost/127.0.0.1 langsung).
  // Sesuaikan port/host dengan server Laravel kamu:
  // - Jika pakai `php artisan serve` di port 8000: http://10.0.2.2:8000/api/mahasiswa
  // - Jika pakai virtual host Laragon (port 80) dan sudah di-resolve: http://10.0.2.2/api/mahasiswa
  final String apiUrl = 'http://10.0.2.2:8000/api/mahasiswa';

  @override
  void onInit() {
    super.onInit();
    tangkapDataMahasiswa();
  }

  Future<void> tangkapDataMahasiswa() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        mahasiswaList.value =
            data.map((item) => Mahasiswa.fromJson(item)).toList();
      } else {
        throw Exception('Gagal Ambil Data mahasiswa');
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat data: $e');
    }
  }

  Future<void> addMahasiswa(Mahasiswa mahasiswa) async {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {"Content-Type": "application/json"},
      body: json.encode(mahasiswa.toJson()),
    );
    if (response.statusCode == 201) {
      mahasiswaList.add(Mahasiswa.fromJson(json.decode(response.body)));
    } else {
      throw Exception('Gagal Simpan Data mahasiswa');
    }
  }

  Future<void> simpanMahasiswa(Mahasiswa mahasiswa) async {
    try {
      await addMahasiswa(mahasiswa);
    } catch (e) {
      Get.snackbar('Error', 'Gagal menyimpan data: $e');
    }
  }

  Future<void> ubahMahasiswa(int id, Mahasiswa mahasiswa) async {
    try {
      await updateMahasiswa(id, mahasiswa);
    } catch (e) {
      Get.snackbar('Error', 'Gagal mengubah data: $e');
    }
  }

  Future<void> updateMahasiswa(int id, Mahasiswa mahasiswa) async {
    final response = await http.put(
      Uri.parse('$apiUrl/$id'),
      headers: {"Content-Type": "application/json"},
      body: json.encode(mahasiswa.toJson()),
    );
    if (response.statusCode == 200) {
      final index = mahasiswaList.indexWhere((m) => m.id == id);
      if (index != -1) {
        mahasiswaList[index] = Mahasiswa.fromJson(json.decode(response.body));
      }
    } else {
      throw Exception('Gagal Ubah Data mahasiswa');
    }
  }

  Future<void> hapusMahasiswa(int id) async {
    try {
      final response = await http.delete(Uri.parse('$apiUrl/$id'));
      if (response.statusCode == 204 || response.statusCode == 200) {
        mahasiswaList.removeWhere((m) => m.id == id);
      } else {
        throw Exception('Gagal Hapus Data mahasiswa');
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal menghapus data: $e');
    }
  }
}