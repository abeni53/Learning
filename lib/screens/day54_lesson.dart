import 'package:flutter/material.dart';

// =====================================================================
// DAY 54: SKELETON LOADERS & MICRO-INTERACTIONS
// ---------------------------------------------------------------------
// Modern mobile UX standards have evolved beyond generic full-screen
// CircularProgressIndicators.
//
// Industry leaders (YouTube, Facebook, LinkedIn) use:
// 1. Shimmer Skeleton Placeholders: Giving users an instant layout preview
//    while network payloads stream in.
// 2. Micro-interactions: Subtle animated feedback (e.g. bouncy spring curves,
//    heart pop bursts, custom ripple splash physics).
// 3. Perceived Performance: Shimmer loaders reduce cognitive waiting time
//    even when the network latency is identical.
//
// In this lesson we master:
// - Custom Shimmer skeleton widget with continuous gradient sweep.
// - Bouncy spring physics button with ScaleTransition & Curves.elasticOut.
// - Interactive toggle between Skeleton state and Content Loaded state.
// =====================================================================

class Day54LessonView extends StatefulWidget {
  const Day54LessonView({super.key});

  @override
  State<Day54LessonView> createState() => _Day54LessonViewState();
}

class _Day54LessonViewState extends State<Day54LessonView> with TickerProviderStateMixin {
  bool _isLoading = true;
  late final AnimationController _shimmerController;
  late final AnimationController _likeController;
  late final Animation<double> _likeScaleAnimation;
  bool _isLiked = false;
  int _likeCount = 142;

  @override
  void initState() {
    super.initState();
    // 1. Shimmer loop
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    // 2. Bouncy Micro-interaction spring animation
    _likeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _likeScaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4).chain(CurveTween(curve: Curves.easeOut)), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.0).chain(CurveTween(curve: Curves.elasticOut)), weight: 50),
    ]).animate(_likeController);
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    _likeController.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
      _likeCount += _isLiked ? 1 : -1;
    });

    _likeController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 54: Skeletons & Micro-Interactions'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section 1: Concept banner
          Card(
            color: const Color(0xFF1E272E),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome, color: Color(0xFF00D2D3)),
                      SizedBox(width: 8),
                      Text(
                        'Perceived Performance & Feedback',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Skeleton screens provide structural layout cues before network requests finish, '
                    'reducing perceived loading duration. Micro-interactions add polish that makes '
                    'apps feel tactile and responsive.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 2: Loading State Toggle Control
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isLoading ? 'State: SKELETON SHIMMER' : 'State: CONTENT LOADED',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _isLoading ? Colors.orange.shade800 : Colors.teal,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text('Toggle to compare skeleton vs loaded card', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                  Switch(
                    value: _isLoading,
                    activeColor: const Color(0xFF00D2D3),
                    onChanged: (val) => setState(() => _isLoading = val),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 3: Shimmer Skeleton vs Loaded Product Card
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: AnimatedCrossFade(
                duration: const Duration(milliseconds: 350),
                crossFadeState: _isLoading ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                firstChild: _buildSkeletonCard(),
                secondChild: _buildLoadedCard(),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 4: Micro-interaction Bouncy Button
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Micro-Interaction: Elastic Heart Pop', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 6),
                  const Text('Custom tween sequence with Curves.elasticOut spring physics.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ScaleTransition(
                        scale: _likeScaleAnimation,
                        child: IconButton(
                          icon: Icon(
                            _isLiked ? Icons.favorite : Icons.favorite_border,
                            color: _isLiked ? Colors.red : Colors.grey,
                            size: 32,
                          ),
                          onPressed: _toggleLike,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$_likeCount likes',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Shimmer Skeleton representation
  Widget _buildSkeletonCard() {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: const [
                Color(0xFFE0E0E0),
                Color(0xFFF5F5F5),
                Color(0xFFE0E0E0),
              ],
              stops: [
                _shimmerController.value - 0.3,
                _shimmerController.value,
                _shimmerController.value + 0.3,
              ],
            ).createShader(bounds);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(12)),
              ),
              const SizedBox(height: 12),
              Container(
                height: 18,
                width: 220,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4)),
              ),
              const SizedBox(height: 8),
              Container(
                height: 14,
                width: 140,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4)),
              ),
            ],
          ),
        );
      },
    );
  }

  // Loaded real content
  Widget _buildLoadedCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 160,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.teal.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: Icon(Icons.headphones, size: 64, color: Colors.teal),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Noise Cancelling Studio Headphones',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 4),
        const Text(
          '\$299.00 · In Stock',
          style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }
}
