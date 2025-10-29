import 'package:flutter/material.dart';
import 'package:hiali/helpers/helpers.dart';
import 'dart:convert';

class SearchBottomSheet extends StatefulWidget {
  final Function(Map<String, String>)? onSearch;
  
  SearchBottomSheet({this.onSearch});

  @override
  _SearchBottomSheetState createState() => _SearchBottomSheetState();
}

class _SearchBottomSheetState extends State<SearchBottomSheet> {
  final TextEditingController _jobController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  bool _isSearching = false;
  static const String _recentSearchesKey = 'recent_searches';

  List<Map<String, String>> recentSearches = [];

  @override
  void initState() {
    super.initState();
    _jobController.text = '';
    _locationController.text = '';
    _loadRecentSearches();
  }

  // Load recent searches from cache
  Future<void> _loadRecentSearches() async {
    try {
      final cachedSearches = CacheHelper.getString(_recentSearchesKey);
      if (cachedSearches != null) {
        final List<dynamic> decoded = jsonDecode(cachedSearches);
        setState(() {
          recentSearches = decoded.map((e) => Map<String, String>.from(e)).toList();
        });
      }
    } catch (e) {
      print('Error loading recent searches: $e');
      // Keep the default empty list if there's an error
    }
  }

  // Save recent searches to cache
  Future<void> _saveRecentSearches() async {
    try {
      final encoded = jsonEncode(recentSearches);
      await CacheHelper.saveString(_recentSearchesKey, encoded);
    } catch (e) {
      print('Error saving recent searches: $e');
    }
  }

  // Add search to recent searches
  Future<void> _addToRecentSearches(String job, String location) async {
    final newSearch = {
      'job': job,
      'location': location,
    };
    
    setState(() {
      // Remove if already exists
      recentSearches.removeWhere((search) => 
        search['job'] == newSearch['job'] && 
        search['location'] == newSearch['location']
      );
      
      // Add to beginning
      recentSearches.insert(0, newSearch);
      
      // Keep only last 10 searches
      if (recentSearches.length > 10) {
        recentSearches = recentSearches.sublist(0, 10);
      }
    });
    
    await _saveRecentSearches();
  }

  Future<void> _performSearch({String? jobTitle, String? location}) async {
    final job = jobTitle ?? _jobController.text.trim();
    final loc = location ?? _locationController.text.trim();
    
    if (job.isEmpty && loc.isEmpty) {
      showCustomToast(context, "Search", "Please enter job title or location");
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      // Build search parameters
      Map<String, String> searchParams = {};
      
      if (job.isNotEmpty) {
        searchParams['keyword'] = job;
      }
      
      if (loc.isNotEmpty) {
        searchParams['location'] = loc;
      }

      // Add to recent searches
      await _addToRecentSearches(job, loc);

      // Update text fields if called from recent search
      if (jobTitle != null || location != null) {
        setState(() {
          _jobController.text = job;
          _locationController.text = loc;
        });
      }

      // Call the search callback
      if (widget.onSearch != null) {
        widget.onSearch!(searchParams);
      }
      
      // Close the bottom sheet
      Navigator.pop(context);
      
    } catch (e) {
      showCustomToast(context, "Error", "Search failed. Please try again.");
    } finally {
      setState(() {
        _isSearching = false;
      });
    }
  }

  // Remove a recent search
  Future<void> _removeRecentSearch(int index) async {
    setState(() {
      recentSearches.removeAt(index);
    });
    await _saveRecentSearches();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.arrow_back, size: 24, color: Colors.black),
                ),
                Expanded(child: SizedBox()),
                Text(
                  'Search',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFFF6B35),
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Job Title Search Field
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: _isSearching ? null : () => _performSearch(),
                          child: _isSearching 
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Color(0xFFFF6B35),
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(Icons.search, color: Color(0xFFFF6B35), size: 20),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _jobController,
                            onSubmitted: (_) => _performSearch(),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Job title, keywords...',
                              hintStyle: TextStyle(color: Colors.grey[500]),
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (_jobController.text.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _jobController.clear();
                              });
                            },
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: Colors.grey[400],
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Location Search Field
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.location_on, color: Colors.grey[600], size: 20),
                        SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _locationController,
                            onSubmitted: (_) => _performSearch(),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'City, state, country...',
                              hintStyle: TextStyle(color: Colors.grey[500]),
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (_locationController.text.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _locationController.clear();
                              });
                            },
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: Colors.grey[400],
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 32),
                  
                  // Recent Searches
                  if (recentSearches.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent searches',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        GestureDetector(
                          onTap: () async {
                            setState(() {
                              recentSearches.clear();
                            });
                            await CacheHelper.remove(_recentSearchesKey);
                          },
                          child: Text(
                            'Clear all',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFFFF6B35),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Recent Search Items
                    Expanded(
                      child: ListView.builder(
                        itemCount: recentSearches.length,
                        itemBuilder: (context, index) {
                          final search = recentSearches[index];
                          return Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey[200]!),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.history,
                                    color: Colors.grey[600],
                                    size: 18,
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        _performSearch(
                                          jobTitle: search['job']!,
                                          location: search['location']!,
                                        );
                                      },
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          if (search['job']!.isNotEmpty)
                                            Text(
                                              search['job']!,
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.black,
                                              ),
                                            ),
                                          if (search['location']!.isNotEmpty)
                                            Text(
                                              search['location']!,
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => _removeRecentSearch(index),
                                    child: Container(
                                      padding: EdgeInsets.all(4),
                                      child: Icon(
                                        Icons.close,
                                        color: Colors.grey[500],
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              color: Colors.grey[400],
                              size: 48,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No recent searches',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Start searching to see your history here',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _jobController.dispose();
    _locationController.dispose();
    super.dispose();
  }
}