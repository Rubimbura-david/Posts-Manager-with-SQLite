import '../database/database_helper.dart';
import '../models/post.dart';

Future<void> addInitialPosts() async {
  final dbHelper = DatabaseHelper();
  final existingPosts = await dbHelper.getAllPosts();
  
  if (existingPosts.isEmpty) {
    final now = DateTime.now();
    final initialPosts = [
      Post(
        title: 'Welcome to Offline Posts Manager',
        content: 'This app allows you to manage posts even without internet connection. All data is stored locally using SQLite database.',
        createdAt: now,
        updatedAt: now,
      ),
      Post(
        title: 'How to Create a Post',
        content: 'Tap the + button to create a new post. Fill in the title and content, then save. Your post will be stored locally.',
        createdAt: now,
        updatedAt: now,
      ),
    ];
    
    for (var post in initialPosts) {
      await dbHelper.insertPost(post.toMap());
    }
  }
}