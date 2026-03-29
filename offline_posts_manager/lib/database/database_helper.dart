import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      // Get the database path
      String databasesPath = await getDatabasesPath();
      String path = join(databasesPath, 'posts.db');

      print('📁 Database path: $path');

      // Open the database
      Database db = await openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
      );

      print('✅ Database initialized successfully');
      return db;
    } catch (e) {
      print('❌ Database error: $e');
      throw Exception('Failed to initialize database: $e');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    print(' Creating database tables...');

    await db.execute('''
      CREATE TABLE posts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    print('Posts table created');

    // Add sample data
    String now = DateTime.now().toIso8601String();

    await db.insert('posts', {
      'title': 'Welcome to Offline Posts Manager',
      'content':
          'This app stores data locally using SQLite. All your posts are saved on your device!',
      'createdAt': now,
      'updatedAt': now,
    });

    await db.insert('posts', {
      'title': 'How to Use This App',
      'content':
          '• Tap + to add a new post\n• Tap on any post to view details\n• Use edit icon to modify\n• Use delete icon to remove\n\nAll data is stored offline!',
      'createdAt': now,
      'updatedAt': now,
    });

    print('✅ Sample posts added');
  }

  // CREATE: Insert a new post
  Future<int> insertPost(Map<String, dynamic> post) async {
    try {
      Database db = await database;
      int id = await db.insert('posts', post);
      print('✅ Post inserted with ID: $id');
      return id;
    } catch (e) {
      print('❌ Error inserting post: $e');
      throw Exception('Failed to insert post: $e');
    }
  }

  // READ: Get all posts
  Future<List<Map<String, dynamic>>> getAllPosts() async {
    try {
      Database db = await database;
      List<Map<String, dynamic>> posts = await db.query(
        'posts',
        orderBy: 'createdAt DESC',
      );
      print('📖 Retrieved ${posts.length} posts');
      return posts;
    } catch (e) {
      print('❌ Error getting posts: $e');
      throw Exception('Failed to fetch posts: $e');
    }
  }

  // READ: Get a single post by ID
  Future<Map<String, dynamic>?> getPostById(int id) async {
    try {
      Database db = await database;
      List<Map<String, dynamic>> result = await db.query(
        'posts',
        where: 'id = ?',
        whereArgs: [id],
      );
      return result.isNotEmpty ? result.first : null;
    } catch (e) {
      print('❌ Error getting post: $e');
      throw Exception('Failed to fetch post: $e');
    }
  }

  // UPDATE: Update an existing post
  Future<int> updatePost(Map<String, dynamic> post) async {
    try {
      Database db = await database;
      int count = await db.update(
        'posts',
        post,
        where: 'id = ?',
        whereArgs: [post['id']],
      );
      print('✅ Updated $count post(s)');
      return count;
    } catch (e) {
      print('❌ Error updating post: $e');
      throw Exception('Failed to update post: $e');
    }
  }

  // DELETE: Delete a post
  Future<int> deletePost(int id) async {
    try {
      Database db = await database;
      int count = await db.delete(
        'posts',
        where: 'id = ?',
        whereArgs: [id],
      );
      print('✅ Deleted $count post(s)');
      return count;
    } catch (e) {
      print('❌ Error deleting post: $e');
      throw Exception('Failed to delete post: $e');
    }
  }

  // CHECK: Check if database is initialized
  Future<bool> isDatabaseInitialized() async {
    try {
      await database;
      return true;
    } catch (e) {
      print('❌ Database not initialized: $e');
      return false;
    }
  }

  // DELETE ALL: Delete all posts (optional)
  Future<int> deleteAllPosts() async {
    try {
      Database db = await database;
      int count = await db.delete('posts');
      print('✅ Deleted $count all posts');
      return count;
    } catch (e) {
      print('❌ Error deleting all posts: $e');
      throw Exception('Failed to delete all posts: $e');
    }
  }

  // GET COUNT: Get number of posts
  Future<int> getPostCount() async {
    try {
      Database db = await database;
      List<Map<String, dynamic>> result =
          await db.rawQuery('SELECT COUNT(*) as count FROM posts');
      int count = Sqflite.firstIntValue(result) ?? 0;
      print('📊 Total posts: $count');
      return count;
    } catch (e) {
      print('❌ Error getting count: $e');
      return 0;
    }
  }
}
