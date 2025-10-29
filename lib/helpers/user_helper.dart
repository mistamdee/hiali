import 'api_helper.dart';
import 'cache_helper.dart';

class UserHelper {
  // Get current user details from API
  static Future<ApiResponse> getUserDetails() async {
    final response = await ApiHelper.get('/user/get-user');
    
    if (response.success && response.data != null) {
      // Cache the user data
      await CacheHelper.saveUser(response.data['user']);
      
      // Cache interests and job suits separately
      if (response.data['user']['interests'] != null) {
        await CacheHelper.saveUserInterests(
          List<Map<String, dynamic>>.from(response.data['user']['interests'])
        );
      }
      
      if (response.data['user']['job_suits'] != null) {
        await CacheHelper.saveJobSuits(
          List<Map<String, dynamic>>.from(response.data['user']['job_suits'])
        );
      }
    }
    
    return response;
  }

  // Update user location
  static Future<ApiResponse> updateLocation(String location) async {
    final response = await ApiHelper.post('/user/update-location', {
      'location': location,
    });
    
    if (response.success) {
      // Update cached user data
      await CacheHelper.updateUserData({'location': location});
    }
    
    return response;
  }

  // Store job suits
  static Future<ApiResponse> storeJobSuits(List<String> types) async {
    final response = await ApiHelper.post('/job-suits', {
      'types': types,
    });
    
    if (response.success) {
      // Update cache
      final jobSuits = types.map((type) => {'type': type}).toList();
      await CacheHelper.saveJobSuits(jobSuits);
    }
    
    return response;
  }

  // Store user interests
  static Future<ApiResponse> storeUserInterests(List<int> interestIds) async {
    final response = await ApiHelper.post('/user-interests', {
      'interest_ids': interestIds,
    });
    
    if (response.success) {
      // Refresh user data to get updated interests
      await getUserDetails();
    }
    
    return response;
  }

  // Check if user is logged in
  static bool isLoggedIn() {
    return CacheHelper.hasToken() && CacheHelper.isLoggedIn();
  }

  // Check if user email is verified
  static bool isEmailVerified() {
    return CacheHelper.isEmailVerified();
  }

  // Get cached user data
  static Map<String, dynamic>? getCachedUser() {
    return CacheHelper.getUser();
  }

  // Get user ID
  static String? getUserId() {
    return CacheHelper.getUserId();
  }

  // Get user name
  static String? getUserName() {
    return CacheHelper.getUserName();
  }

  // Get user email
  static String? getUserEmail() {
    return CacheHelper.getUserEmail();
  }

  // Get user location
  static String? getUserLocation() {
    return CacheHelper.getUserLocation();
  }

  // Get user interests
  static List<Map<String, dynamic>> getUserInterests() {
    return CacheHelper.getUserInterests();
  }

  // Get user job suits
  static List<Map<String, dynamic>> getUserJobSuits() {
    return CacheHelper.getJobSuits();
  }

  // Logout user
  static Future<void> logout() async {
    await CacheHelper.logout();
  }

  // Refresh user data
  static Future<ApiResponse> refreshUserData() async {
    return await getUserDetails();
  }

  // Check if user has completed profile setup
  static bool hasCompletedProfile() {
    final user = getCachedUser();
    if (user == null) return false;
    
    final hasInterests = getUserInterests().isNotEmpty;
    final hasJobSuits = getUserJobSuits().isNotEmpty;
    final hasLocation = getUserLocation() != null && getUserLocation()!.isNotEmpty;
    
    return hasInterests && hasJobSuits && hasLocation;
  }

  // Get user profile completion percentage
  static double getProfileCompletionPercentage() {
    double completion = 0.0;
    
    // Basic info (always present after registration) - 40%
    if (getUserName() != null && getUserEmail() != null) {
      completion += 0.4;
    }
    
    // Email verification - 20%
    if (isEmailVerified()) {
      completion += 0.2;
    }
    
    // Location - 20%
    if (getUserLocation() != null && getUserLocation()!.isNotEmpty) {
      completion += 0.2;
    }
    
    // Interests - 10%
    if (getUserInterests().isNotEmpty) {
      completion += 0.1;
    }
    
    // Job suits - 10%
    if (getUserJobSuits().isNotEmpty) {
      completion += 0.1;
    }
    
    return completion;
  }

  // Get profile completion status text
  static String getProfileCompletionStatus() {
    final percentage = getProfileCompletionPercentage();
    
    if (percentage == 1.0) {
      return "Profile Complete";
    } else if (percentage >= 0.8) {
      return "Almost Complete";
    } else if (percentage >= 0.6) {
      return "Good Progress";
    } else if (percentage >= 0.4) {
      return "Getting Started";
    } else {
      return "Incomplete Profile";
    }
  }

  // Get missing profile steps
  static List<String> getMissingProfileSteps() {
    List<String> missing = [];
    
    if (!isEmailVerified()) {
      missing.add("Verify your email");
    }
    
    if (getUserLocation() == null || getUserLocation()!.isEmpty) {
      missing.add("Add your location");
    }
    
    if (getUserInterests().isEmpty) {
      missing.add("Select your interests");
    }
    
    if (getUserJobSuits().isEmpty) {
      missing.add("Choose job preferences");
    }
    
    return missing;
  }
}