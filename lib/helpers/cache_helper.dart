import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CacheHelper {
  static SharedPreferences? _prefs;

  // Initialize SharedPreferences
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Get SharedPreferences instance
  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('CacheHelper not initialized. Call CacheHelper.init() first.');
    }
    return _prefs!;
  }

  // Keys
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _userInterestsKey = 'user_interests';
  static const String _jobSuitsKey = 'job_suits';
  static const String _savedJobsKey = 'saved_jobs';

  // Token Management
  static Future<bool> saveToken(String token) async {
    return await prefs.setString(_tokenKey, token);
  }

  static String? getToken() {
    return prefs.getString(_tokenKey);
  }

  static Future<bool> removeToken() async {
    return await prefs.remove(_tokenKey);
  }

  static bool hasToken() {
    return prefs.containsKey(_tokenKey) && getToken() != null;
  }

  // User Data Management
  static Future<bool> saveUser(Map<String, dynamic> userData) async {
    final userJson = jsonEncode(userData);
    return await prefs.setString(_userKey, userJson);
  }

  static Map<String, dynamic>? getUser() {
    final userJson = prefs.getString(_userKey);
    if (userJson != null) {
      return jsonDecode(userJson);
    }
    return null;
  }

  static Future<bool> removeUser() async {
    return await prefs.remove(_userKey);
  }

  // Login Status
  static Future<bool> setLoggedIn(bool isLoggedIn) async {
    return await prefs.setBool(_isLoggedInKey, isLoggedIn);
  }

  static bool isLoggedIn() {
    return prefs.getBool(_isLoggedInKey) ?? false;
  }


  static Future<bool> saveFCMToken(String token) async {
    return await prefs.setString('fcm_token', token);
  }

  static String? getFCMToken() {
    return prefs.getString('fcm_token');
  }

  // User Interests
  static Future<bool> saveUserInterests(List<Map<String, dynamic>> interests) async {
    final interestsJson = jsonEncode(interests);
    return await prefs.setString(_userInterestsKey, interestsJson);
  }

  static List<Map<String, dynamic>> getUserInterests() {
    final interestsJson = prefs.getString(_userInterestsKey);
    if (interestsJson != null) {
      final List<dynamic> decoded = jsonDecode(interestsJson);
      return decoded.cast<Map<String, dynamic>>();
    }
    return [];
  }

  // Job Suits
  static Future<bool> saveJobSuits(List<Map<String, dynamic>> jobSuits) async {
    final jobSuitsJson = jsonEncode(jobSuits);
    return await prefs.setString(_jobSuitsKey, jobSuitsJson);
  }

  static List<Map<String, dynamic>> getJobSuits() {
    final jobSuitsJson = prefs.getString(_jobSuitsKey);
    if (jobSuitsJson != null) {
      final List<dynamic> decoded = jsonDecode(jobSuitsJson);
      return decoded.cast<Map<String, dynamic>>();
    }
    return [];
  }

  // Saved Jobs (for offline access)
  static Future<bool> saveSavedJobs(List<Map<String, dynamic>> savedJobs) async {
    final savedJobsJson = jsonEncode(savedJobs);
    return await prefs.setString(_savedJobsKey, savedJobsJson);
  }

  static List<Map<String, dynamic>> getSavedJobs() {
    final savedJobsJson = prefs.getString(_savedJobsKey);
    if (savedJobsJson != null) {
      final List<dynamic> decoded = jsonDecode(savedJobsJson);
      return decoded.cast<Map<String, dynamic>>();
    }
    return [];
  }

  // Generic Save/Get methods
  static Future<bool> saveString(String key, String value) async {
    return await prefs.setString(key, value);
  }

  static String? getString(String key) {
    return prefs.getString(key);
  }

  static Future<bool> saveInt(String key, int value) async {
    return await prefs.setInt(key, value);
  }

  static int? getInt(String key) {
    return prefs.getInt(key);
  }

  static Future<bool> saveBool(String key, bool value) async {
    return await prefs.setBool(key, value);
  }

  static bool? getBool(String key) {
    return prefs.getBool(key);
  }

  static Future<bool> saveList(String key, List<String> value) async {
    return await prefs.setStringList(key, value);
  }

  static List<String>? getList(String key) {
    return prefs.getStringList(key);
  }

  // Remove specific key
  static Future<bool> remove(String key) async {
    return await prefs.remove(key);
  }

  // Check if key exists
  static bool containsKey(String key) {
    return prefs.containsKey(key);
  }

  // Clear all data
  static Future<bool> clearAll() async {
    return await prefs.clear();
  }

  // Logout - clear user related data
  static Future<void> logout() async {
    await removeToken();
    await removeUser();
    await setLoggedIn(false);
    await remove(_userInterestsKey);
    await remove(_jobSuitsKey);
    await remove(_savedJobsKey);
  }

  // Helper methods for user data
  static String? getUserId() {
    final user = getUser();
    return user?['user']?['id']?.toString();
  }

  static String? getUserName() {
    final user = getUser();
    return user?['user']?['name'];
  }

  static String? getUserEmail() {
    final user = getUser();
    return user?['user']?['email'];
  }

  static String? getUserLocation() {
    final user = getUser();
    return user?['user']?['location'];
  }

  static bool isEmailVerified() {
    final user = getUser();
    return user?['email_verified_at'] != null;
  }

  // Update user data partially
  static Future<bool> updateUserData(Map<String, dynamic> updates) async {
    final currentUser = getUser();
    if (currentUser != null) {
      // Merge updates with current user data
      final updatedUser = Map<String, dynamic>.from(currentUser);
      if (updatedUser['user'] != null) {
        updatedUser['user'] = Map<String, dynamic>.from(updatedUser['user'])..addAll(updates);
      }
      return await saveUser(updatedUser);
    }
    return false;
  }


  static Future<bool> isDeepLinkHandled(String uri) async {
    // Implement logic to check if deep link has been handled
    // Example using SharedPreferences:
    // final prefs = await SharedPreferences.getInstance();
    // return prefs.getBool('deep_link_$uri') ?? false;
    return false; // Replace with actual implementation
  }

  static Future<void> markDeepLinkHandled(String uri) async {
    // Implement logic to mark deep link as handled
    // Example using SharedPreferences:
    // final prefs = await SharedPreferences.getInstance();
    // await prefs.setBool('deep_link_$uri', true);
  }

 
}