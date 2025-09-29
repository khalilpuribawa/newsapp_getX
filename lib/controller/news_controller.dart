import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/state_manager.dart';
import 'package:http/http.dart' as http;

class NewsController extends GetxController {
  final baseUrl = 'https://berita-indo-api.vercel.app/v1/';
  var url = 'https://berita-indo-api.vercel.app/v1/cnn-news/'.obs;
  var isTheme = false.obs;
  var search = ''.obs;
  var bookMarks = <Map<String, dynamic>>[].obs;
  var isLoading = true.obs;
  var allNews = <Map<String, dynamic>>[].obs;
  var filteredNews = <Map<String, dynamic>>[].obs;
  var selectedCategory = 'cnn-news'.obs; // Default category
  final pageController = PageController();
  var currentPage = 0.obs;
  Timer? _timer;
  var nasionalNews = [].obs;

  Future<void> fetchNasionalNews() async {
    try {
      isLoading.value = true;
      final response = await http.get(Uri.parse('https://berita-indo-api.vercel.app/v1/cnn-news/nasional'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        nasionalNews.value = data['data'];
      }
    } catch (e) {
      print(e);
    } finally {
      isLoading.value = false;
    }
  }



  // Metode untuk memulai pergerakan otomatis
  void startCarouselAutoScroll() {
  _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
    int nextPage = currentPage.value + 1;
    if (nextPage >= filteredNews.length || nextPage >= 5) {
      nextPage = 0;
    }
    currentPage.value = nextPage;
  });
}

// Metode untuk menghentikan pergerakan otomatis
void stopCarouselAutoScroll() {
  _timer?.cancel();
}


  

@override
  void onInit() {
    super.onInit();
    // Fetch initial news when the controller is created
    fetchNews(category: selectedCategory.value);
    fetchNasionalNews(); 
    startCarouselAutoScroll();
  }
  void onClose() {
    // Panggil metode ini saat controller ditutup
    stopCarouselAutoScroll();
    pageController.dispose();
    super.onClose();
  }

  Future<void> fetchNews({required String category}) async {
    try {
      isLoading.value = true;
      final response = await http.get(Uri.parse(baseUrl + category));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        final List<dynamic> newsData = jsonResponse['data'];
        
        // Populate the reactive lists
        allNews.value = newsData.cast<Map<String, dynamic>>().toList();
        filteredNews.value = allNews;
      } else {
        // Handle API errors
        print('Failed to load news: ${response.statusCode}');
        allNews.value = [];
        filteredNews.value = [];
      }
    } catch (e) {
      // Handle network or parsing errors
      print('Error fetching news: $e');
      allNews.value = [];
      filteredNews.value = [];
    } finally {
      isLoading.value = false;
    }
  }


  Future<Map<String, dynamic>> getDetail(int number) async{
    final response = await http.get(Uri.parse(url.value + number.toString()));

    if(response.statusCode == 200){
      final json = jsonDecode(response.body);
      return json;
    }else{
      throw Exception('Failed to load news detail');
    }
  }

  void changeTheme(){
    isTheme.value = !isTheme.value;
    if(isTheme.value){
      Get.changeTheme(ThemeData.dark());
    }else{
      Get.changeTheme(ThemeData.light());
    }
  }

  void addBookMark(Map<String, dynamic> news){
    if(!bookMarks.contains(news)){
      bookMarks.add(news);
    }
  }

  void removeBookMark(Map<String, dynamic> news){
    bookMarks.remove(news);
  }

void searchNews(String query) {
    if (query.isEmpty) {
      filteredNews.value = allNews;
    } else {
      filteredNews.value = allNews.where((item) {
        final title = (item['title'] as String).toLowerCase();
        return title.contains(query.toLowerCase());
      }).toList();
    }
  }
  bool isBookMark(Map<String, dynamic> news){
    return bookMarks.contains(news);
  }

    Future<List<dynamic>> fetchNewsList() async {
    final url = Uri.parse('https://berita-indo-api.vercel.app/v1/cnn-news/');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal memuat daftar berita');
    }
  }

}
