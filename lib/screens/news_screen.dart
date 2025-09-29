import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:news_app/controller/news_controller.dart';
import 'package:news_app/screens/news_bookmark.dart';
import 'package:news_app/screens/news_detail.dart';
import 'package:intl/intl.dart';

class NewsScreen extends StatelessWidget {
  final c = Get.put(NewsController());
  final _isSearching = false.obs;
  final _searchController = TextEditingController();

  final Map<String, String> _categoryEndpoints = {
    'Semua': 'cnn-news',
    'Nasional': 'cnn-news/nasional',
    'Internasional': 'cnn-news/internasional',
    'Ekonomi': 'cnn-news/ekonomi',
    'Olahraga': 'cnn-news/olahraga',
    'Teknologi': 'cnn-news/teknologi',
    'Hiburan': 'cnn-news/hiburan',
    'Gaya-hidup': 'cnn-news/gaya-hidup',
  };

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: c.isTheme.value
            ? const Color(0xFF1F2937)
            : const Color(0xFFF8FAFC),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: const Color.fromARGB(255, 0, 0, 0),
          
          leading: IconButton(
            icon: const Icon(Icons.bookmark, color: Colors.white),
            onPressed: () {
              Get.to(() => NewsBookmark()); 
            },
          ),
          
          centerTitle: true, 
          
          title: Obx(
            () => _isSearching.value
                ? TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    cursorColor: Colors.white,
                    decoration: const InputDecoration(
                      hintText: 'Cari berita...',
                      hintStyle: TextStyle(color: Colors.white70),
                      border: InputBorder.none,
                    ),
                    onChanged: (value) {
                      c.searchNews(value);
                    },
                  )
                : const Text(
                    'Latest News',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
          actions: [
            Obx(
              () => IconButton(
                onPressed: () {
                  _isSearching.value = !_isSearching.value;
                  if (!_isSearching.value) {
                    _searchController.clear();
                    c.searchNews('');
                  }
                },
                icon: Icon(
                  _isSearching.value ? Icons.close : Icons.search,
                  color: Colors.white,
                ),
              ),
            ),
            Obx(
              () => IconButton(
                onPressed: () {
                  c.changeTheme();
                },
                icon: Icon(
                  c.isTheme.value ? Icons.dark_mode : Icons.light_mode,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),

        body: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                height: 70,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Obx(
                    () => Row(
                      children: _categoryEndpoints.keys.map((categoryName) {
                        final isSelected = c.selectedCategory.value == _categoryEndpoints[categoryName];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5.0),
                          child: ChoiceChip(
                            selected: isSelected,
                            label: Text(categoryName),
                            labelStyle: TextStyle(
                              color: isSelected ? c.isTheme.value ? Colors.black : Colors.white : c.isTheme.value ? Colors.white : Colors.black,
                            ),
                            onSelected: (selected) {
                              if (selected) {
                                c.selectedCategory.value = _categoryEndpoints[categoryName]!;
                                c.fetchNews(category: c.selectedCategory.value);
                              }
                            },
                            checkmarkColor: c.isTheme.value ? Colors.black : Colors.white,
                            selectedShadowColor: Colors.transparent,
                            selectedColor: c.isTheme.value ? Colors.white : Colors.black,
                            backgroundColor: c.isTheme.value ? Colors.black : Colors.grey[100],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: isSelected ? Colors.transparent : c.isTheme.value ? Colors.white54 : Colors.grey,
                                width: 1,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
              // --- KOREKSI CAROUSEL UTAMA (FADE) ---
              Obx(
                () => c.isLoading.value
                    ? Container(height: 250, child: const Center(child: CircularProgressIndicator()))
                    : Container(
                        height: 250,
                        child: Stack(
                          children: List.generate(
                            c.filteredNews.length > 5 ? 5 : c.filteredNews.length,
                            (index) {
                              final item = c.filteredNews[index];
                              return Obx(
                                () => AnimatedOpacity(
                                  opacity: c.currentPage.value == index ? 1.0 : 0.0,
                                  duration: const Duration(milliseconds: 1000),
                                  // 1. Tambahkan IgnorePointer
                                  child: IgnorePointer(
                                    ignoring: c.currentPage.value != index, // Abaikan jika tidak terlihat penuh
                                    // 2. Tambahkan GestureDetector
                                    child: GestureDetector( 
                                      onTap: () => Get.to(() => NewsDetail(news: item)),
                                      child: Card(
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
                                        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                        clipBehavior: Clip.antiAlias,
                                        child: Stack(
                                          children: [
                                            Positioned.fill(
                                              child: Image.network(
                                                item['image']?['small'] ?? 'https://via.placeholder.com/250x200.png?text=No+Image',
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error, stackTrace) {
                                                  return Container(color: Colors.grey, child: const Icon(Icons.broken_image, color: Colors.white));
                                                },
                                              ),
                                            ),
                                            Positioned(
                                              bottom: 0,
                                              left: 0,
                                              right: 0,
                                              child: Container(
                                                padding: const EdgeInsets.all(10),
                                                color: Colors.black54,
                                                child: Text(item['title'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
              ),
              
              if (c.selectedCategory.value == 'cnn-news')
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 10, 20, 0),
                      child: Text('Indonesia News', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: c.isTheme.value ? Colors.white : Colors.black)),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      height: 250,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: c.nasionalNews.length > 5 ? 5 : c.nasionalNews.length,
                        itemBuilder: (context, index) {
                          final item = c.nasionalNews[index];
                          return GestureDetector( 
                            onTap: () {
                                Get.to(NewsDetail(news: item));
                            },
                            child: SizedBox(
                              width: 300,
                              child: Card(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                clipBehavior: Clip.antiAlias,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Image.network(item['image']?['small'] ?? 'https://via.placeholder.com/250x200.png?text=No+Image', height: 150, width: double.infinity, fit: BoxFit.cover),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(item['title'], style: TextStyle(fontWeight: FontWeight.bold, color: c.isTheme.value ? Colors.white : Colors.black), maxLines: 2, overflow: TextOverflow.ellipsis),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                      child: Text(_formatTimeDifference(item['isoDate']), style: TextStyle(fontSize: 12, color: c.isTheme.value ? Colors.grey : Colors.black54)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Obx(
                  () {
                    if (c.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (c.filteredNews.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: const Color(0xFFD8B100).withOpacity(0.1), borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.search_off, color: Color(0xFFD8B100), size: 48)),
                            const SizedBox(height: 16),
                            Text('Tidak Ada Berita', style: TextStyle(color: c.isTheme.value ? const Color(0xFFE5E7EB) : const Color(0xFF374151), fontSize: 18, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            Text('Coba cari dengan kata kunci lain', style: TextStyle(color: c.isTheme.value ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280), fontSize: 14)),
                          ],
                        ),
                      );
                    } else {
                      return ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: c.filteredNews.length,
                        itemBuilder: (context, index) {
                          final item = c.filteredNews[index];
                          return GestureDetector(
                            onTap: () {
                              Get.to(NewsDetail(news: item));
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: c.isTheme.value ? const Color(0xFF374151) : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(c.isTheme.value ? 0.3 : 0.05), blurRadius: 6, offset: const Offset(0, 2))],
                              ),
                              child: Stack(
                                children: [ 
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(8),
                                          child: Image.network(
                                            item['image']['large'],
                                            width: 100,
                                            height: 100,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return Container(width: 100, height: 100, color: Colors.grey[200], child: const Icon(Icons.broken_image, color: Colors.grey));
                                            },
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(0, 16, 40, 16),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(item['title'], style: TextStyle(color: c.isTheme.value ? Colors.white : Colors.black, fontWeight: FontWeight.w600, fontSize: 13), maxLines: 3, overflow: TextOverflow.ellipsis),
                                              const SizedBox(height: 4),
                                              Text(_formatTimeDifference(item['isoDate']), style: TextStyle(color: c.isTheme.value ? Colors.grey[500] : Colors.grey[600], fontSize: 12)),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  // Tombol Bookmark
                                  Obx(
                                    () => Positioned(
                                      right: 5, top: 5,
                                      child: IconButton(
                                        icon: Icon(c.isBookMark(item) ? Icons.bookmark : Icons.bookmark_border, color: c.isTheme.value ? Colors.white : Colors.black),
                                        onPressed: () {
                                          if (c.isBookMark(item)) {c.removeBookMark(item);} else {c.addBookMark(item);}
                                          Get.snackbar(c.isBookMark(item) ? 'Berita ditambahkan ke bookmark' : 'Berita dihapus dari bookmark', item['title'], snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 2));
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }
                  },
                ),
              ),
            ],
            ),
        ),
      ),
    );
  }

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
}