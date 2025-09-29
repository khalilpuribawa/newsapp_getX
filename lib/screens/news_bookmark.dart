import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:news_app/controller/news_controller.dart';
import 'package:news_app/screens/news_detail.dart';

class NewsBookmark extends StatelessWidget {
  // Ubah dari NewsBookmark menjadi BookmarksScreen
  NewsBookmark({Key? key}) : super(key: key);
  
  final NewsController c = Get.find();

  String _formatTimeDifference(String isoDate) {
    final now = DateTime.now();
    final date = DateTime.parse(isoDate).toLocal();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays} hari yang lalu';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} jam yang lalu';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} menit yang lalu';
    } else {
      return 'Baru saja';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: c.isTheme.value ? const Color(0xFF1F2937) : const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: c.isTheme.value ? Colors.black : Colors.white,
          iconTheme: IconThemeData(
            color: c.isTheme.value ? Colors.white : Colors.black,
          ),
          elevation: 0,
          title: Text(
            'Saved News',
            style: TextStyle(
              color: c.isTheme.value ? Colors.white : Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: c.bookMarks.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bookmark_border, color: c.isTheme.value ? Colors.white : Colors.black, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      'Tidak ada berita yang disimpan',
                      style: TextStyle(color: c.isTheme.value ? Colors.white : Colors.black, fontSize: 18),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                itemCount: c.bookMarks.length,
                itemBuilder: (context, index) {
                  final item = c.bookMarks[index];
                  return GestureDetector(
                    onTap: () {
                      // Masuk ke detail screen saat list item diklik
                      Get.to(() => NewsDetail(news: item)); 
                    },
                    child: Container(
  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
  decoration: BoxDecoration(
    color: c.isTheme.value ? const Color(0xFF374151) : Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(c.isTheme.value ? 0.3 : 0.05),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
    ],
  ),
  child: Stack( // Gunakan Stack untuk tombol delete
    children: [
      // --- LAYOUT KUSTOM MENGGANTIKAN LISTTILE ---
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Bagian Gambar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 0, 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                item['image']['small'],
                width: 100, // Lebar gambar
                height: 100, // Tinggi gambar (Diatur secara eksplisit)
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 100,
                    height: 100,
                    color: Colors.grey[200],
                    child: const Icon(Icons.broken_image, color: Colors.grey),
                  );
                },
              ),
            ),
          ),
          // 2. Bagian Teks
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 40, 16), // Padding kanan 40 untuk memberi ruang tombol delete
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['title'],
                    style: TextStyle(color: c.isTheme.value ? Colors.white : Colors.black, fontWeight: FontWeight.w600, fontSize: 13),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTimeDifference(item['isoDate']),
                    style: TextStyle(color: c.isTheme.value ? Colors.grey[500] : Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      // Tombol Delete (Positioned)
      Positioned(
        right: 5,
        top: 5,
        child: IconButton(
          icon: Icon(Icons.delete, color: c.isTheme.value ? Colors.white : Colors.black),
          onPressed: () {
            c.removeBookMark(item);
            Get.snackbar('Dihapus!', 'Berita telah dihapus dari bookmark', snackPosition: SnackPosition.BOTTOM);
          },
        ),
      ),
    ],
  ),
),
                  );
                },
              ),
      ),
    );
  }
}