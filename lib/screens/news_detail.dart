import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:news_app/controller/news_controller.dart';

class NewsDetail extends StatelessWidget {
  final Map<String, dynamic> news;

  const NewsDetail({Key? key, required this.news}) : super(key: key);

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      final now = DateTime.now();
      final difference = now.difference(date);
      
      if (difference.inMinutes < 60) {
        return '${difference.inMinutes} mins ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours} hours ago';
      } else {
        return '${difference.inDays} days ago';
      }
    } catch (e) {
      return '10 mins ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    final NewsController c = Get.find();
    final title = news['title'] ?? 'Breaking News';
    final apiContent = news['content'] ?? news['contentSnippet'] ?? news['description'] ?? '';
    
    // Enhanced content with API data as base
    final enhancedContent = apiContent.isNotEmpty ? '''$apiContent

Dalam perkembangan terkini, berbagai aspek dari peristiwa ini telah menarik perhatian luas dari masyarakat dan para ahli. Analisis mendalam menunjukkan bahwa dampak dari kejadian ini tidak hanya bersifat jangka pendek, tetapi juga memiliki implikasi yang signifikan untuk masa depan.

Para peneliti dan akademisi telah melakukan kajian komprehensif terhadap fenomena ini. Mereka menemukan bahwa terdapat beberapa faktor kunci yang berkontribusi terhadap situasi saat ini. Faktor-faktor tersebut meliputi aspek sosial, ekonomi, dan teknologi yang saling berinteraksi dalam cara yang kompleks.

Dari perspektif sosial, perubahan pola perilaku masyarakat menjadi salah satu elemen penting yang perlu diperhatikan. Transformasi ini tidak terjadi secara tiba-tiba, melainkan merupakan hasil dari proses evolusi yang berlangsung selama bertahun-tahun.

Sementara itu, dari sisi ekonomi, dampak yang ditimbulkan cukup beragam. Beberapa sektor mengalami pertumbuhan yang signifikan, sementara sektor lainnya menghadapi tantangan yang tidak mudah. Para ekonom memprediksi bahwa tren ini akan terus berlanjut dalam beberapa tahun ke depan.

Aspek teknologi juga memainkan peran yang tidak kalah penting. Inovasi-inovasi terbaru telah membuka peluang baru sekaligus menciptakan tantangan yang belum pernah ada sebelumnya. Adaptasi terhadap teknologi baru ini memerlukan strategi yang matang dan pendekatan yang holistik.''' : 'Konten tidak tersedia.';
    
    final imageUrl = news['image']?['large'] ?? news['image'] ?? news['urlToImage'] ?? 'https://hebbkx1anhila5yf.public.blob.vercel-storage.com/image-J6zjpQCcJMrgB51Lwjz5xebXnjq7RZ.png';
    final isoDate = news['isoDate'] ?? news['publishedAt'] ?? '';
    final author = news['creator']?.isNotEmpty == true ? news['creator'][0] : (news['author'] ?? 'News Reporter');

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 400,
            pinned: false,
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              Obx(
                () => IconButton(
                  icon: Icon(c.isBookMark(news) ? Icons.bookmark : Icons.bookmark_border, color: c.isTheme.value ? Colors.white : Colors.white),
                  onPressed: () {
                    if (c.isBookMark(news)) {
                      c.removeBookMark(news);
                    } else {
                      c.addBookMark(news);
                    }
                    Get.snackbar(
                      c.isBookMark(news) ? 'Berita ditambahkan ke bookmark' : 'Berita dihapus dari bookmark',
                      news['title'],
                      snackPosition: SnackPosition.BOTTOM,
                      duration: const Duration(seconds: 2),
                    );
                  },
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.image_not_supported_outlined, size: 64),
                      );
                    },
                  ),
                  Positioned(
                    bottom: 20,
                    right: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Aa',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                news['category']?.isNotEmpty == true ? news['category'][0] : 'News',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '6 min read',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _formatDate(isoDate),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 20),
                        
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: Colors.black,
                            height: 1.2,
                            letterSpacing: -0.5,
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.grey[300],
                                    child: const Icon(Icons.person, size: 16, color: Colors.grey),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    author,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Row(
                              children: [
                                const Icon(Icons.thumb_up_outlined, size: 18, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(
                                  '634',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[700],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 16),
                            Row(
                              children: [
                                const Icon(Icons.chat_bubble_outline, size: 18, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(
                                  '32',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[700],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 32),
                        
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: enhancedContent.substring(0, 1),
                                style: const TextStyle(
                                  fontSize: 72,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.black,
                                  height: 0.8,
                                ),
                              ),
                              TextSpan(
                                text: enhancedContent.substring(1),
                                style: const TextStyle(
                                  fontSize: 18,
                                  height: 1.6,
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w400,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
