import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/article.dart';

class ArticleService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get all articles
  Future<List<Article>> getAllArticles() async {
    try {
      final response = await _supabase
          .from('articles')
          .select()
          .order('created_at', ascending: false);

      final List<Article> articles = (response as List)
          .map((json) => Article.fromJson(json))
          .toList();

      return articles;
    } catch (e) {
      throw Exception('Failed to load articles: $e');
    }
  }

  // Get articles by category
  Future<List<Article>> getArticlesByCategory(String category) async {
    try {
      final response = await _supabase
          .from('articles')
          .select()
          .eq('category', category)
          .order('created_at', ascending: false);

      final List<Article> articles = (response as List)
          .map((json) => Article.fromJson(json))
          .toList();

      return articles;
    } catch (e) {
      throw Exception('Failed to load articles: $e');
    }
  }

  // Search articles by title
  Future<List<Article>> searchArticles(String query) async {
    try {
      final response = await _supabase
          .from('articles')
          .select()
          .ilike('title', '%$query%')
          .order('created_at', ascending: false);

      final List<Article> articles = (response as List)
          .map((json) => Article.fromJson(json))
          .toList();

      return articles;
    } catch (e) {
      throw Exception('Failed to search articles: $e');
    }
  }

  // Get single article by ID
  Future<Article> getArticleById(int id) async {
    try {
      final response = await _supabase
          .from('articles')
          .select()
          .eq('id', id)
          .single();

      return Article.fromJson(response);
    } catch (e) {
      throw Exception('Failed to load article: $e');
    }
  }
}

// ```

// ---

// ## ✅ **Verify Files Created:**

// Your project should now have:
// ```
// lib/
// ├── models/
// │   └── article.dart ✅ (NEW)
// ├── services/
// │   ├── auth_service.dart ✅
// │   └── article_service.dart ✅ (NEW)