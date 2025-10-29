import 'dart:async';
import 'package:flutter/material.dart';

void showCustomToast(BuildContext context, String title, String subtitle, {bool isSuccess = false}) {
  OverlayState overlayState = Overlay.of(context);
  late OverlayEntry overlayEntry;
  
  overlayEntry = OverlayEntry(
    builder: (context) => SwipeableToast(
      title: title,
      subtitle: subtitle,
      isSuccess: isSuccess,
      onDismiss: () => overlayEntry.remove(),
    ),
  );

  overlayState.insert(overlayEntry);
  
  // Auto-remove after 3 seconds
  Timer(Duration(seconds: 3), () {
    if (overlayEntry.mounted) {
      overlayEntry.remove();
    }
  });
}

class SwipeableToast extends StatefulWidget {
  final String title;
  final String subtitle;
  final VoidCallback onDismiss;
  final bool isSuccess;

  const SwipeableToast({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.onDismiss,
    this.isSuccess = false,
  }) : super(key: key);

  @override
  _SwipeableToastState createState() => _SwipeableToastState();
}

class _SwipeableToastState extends State<SwipeableToast>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  double _dragOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    // Start the slide-in animation
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dy;
      // Only allow upward dragging (negative values)
      if (_dragOffset > 0) _dragOffset = 0;
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    // If dragged up enough (more than 50 pixels), dismiss
    if (_dragOffset < -50 || details.velocity.pixelsPerSecond.dy < -500) {
      _animateOut();
    } else {
      // Snap back to original position
      setState(() {
        _dragOffset = 0;
      });
    }
  }

  void _animateOut() {
    _animationController.reverse().then((_) {
      widget.onDismiss();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Array of success titles
    List<String> successTitles = [
      "Success",
      "Email Sent!",
      "Job Posted",
      "Uploaded",
      "Saved",
      "Complete",
    "Profile Updated",
      "Done",
      "Welcome Back!"
    ];
    
    // Check if title is in success titles array
    bool isSuccess = successTitles.contains(widget.title);
    
    return AnimatedBuilder(
      animation: _slideAnimation,
      builder: (context, child) {
        return Positioned(
          top: MediaQuery.of(context).padding.top + 10 + _dragOffset,
          left: 16,
          right: 16,
          child: Transform.translate(
            offset: _slideAnimation.value * 100,
            child: GestureDetector(
              onPanUpdate: _handleDragUpdate,
              onPanEnd: _handleDragEnd,
              onTap: _animateOut, // Tap to dismiss
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSuccess ? Color(0xFFF0F9F0) : Color(0xFFFEF2F2),
                    border: Border.all(
                      color: isSuccess ? Color(0xFF4CAF50) : Color(0xFFFF7242), 
                      width: 1.5
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1D1D1D),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              widget.subtitle,
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF737373),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Close button
                      GestureDetector(
                        onTap: _animateOut,
                        child: Container(
                          padding: EdgeInsets.all(4),
                          child: Icon(
                            Icons.close,
                            size: 18,
                            color: Color(0xFF737373),
                          ),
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
    );
  }
}