import 'package:flutter/material.dart';
import 'package:sustainable_living_app/services/auth_service.dart';
import 'package:sustainable_living_app/screens/auth/login_screen.dart';
import 'package:sustainable_living_app/screens/education/articles_list_screen.dart';
import 'package:sustainable_living_app/theme/app_colors.dart';

/// Home Screen - Main dashboard after user logs in
/// Shows welcome message, stats, and feature cards
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get authentication service instance
    final authService = AuthService();
    
    // Get current logged-in user
    final user = authService.currentUser;
    
    // Extract user's full name from metadata, default to 'User' if not found
    final userName = user?.userMetadata?['full_name'] ?? 'User';

    return Scaffold(
      // App bar with title and logout button
      appBar: AppBar(
        title: const Text('Sustainable Living'),
        actions: [
          // Logout button
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              // Sign out user
              await authService.signOut();
              
              // Navigate back to login screen
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      
      // Main body - scrollable content
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==================== WELCOME SECTION ====================
            // Gradient container with welcome message
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withAlpha(25), // Light green
                    Colors.white,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // "Welcome back" text
                  Text(
                    'Welcome back,',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  
                  // User's name (bold, large)
                  Text(
                    userName,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // Motivational message
                  Text(
                    'Continue your eco journey! 🌱',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ==================== QUICK STATS SECTION ====================
            // Two stat cards showing placeholder data
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  // Carbon Saved stat card
                  Expanded(
                    child: _StatCard(
                      icon: Icons.eco,
                      title: 'Carbon Saved',
                      value: '0 kg',
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Challenges completed stat card
                  Expanded(
                    child: _StatCard(
                      icon: Icons.emoji_events,
                      title: 'Challenges',
                      value: '0',
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // ==================== FEATURES SECTION ====================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section title
                  const Text(
                    'Features',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ========== EDUCATIONAL CONTENT (ACTIVE) ==========
                  _FeatureCard(
                    icon: Icons.school,
                    title: 'Educational Content',
                    description: 'Learn about sustainability and climate',
                    color: AppColors.primary,
                    onTap: () {
                      // Navigate to articles list screen
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ArticlesListScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // ========== CARBON TRACKER (COMING SOON) ==========
                  _FeatureCard(
                    icon: Icons.track_changes,
                    title: 'Carbon Tracker',
                    description: 'Track your daily carbon emissions',
                    color: Colors.blue,
                    isComingSoon: true,
                    onTap: () {
                      // Show "coming soon" message
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Coming soon! 🚀'),
                          backgroundColor: AppColors.info,
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // ========== WASTE TRACKER (COMING SOON) ==========
                  _FeatureCard(
                    icon: Icons.delete_outline,
                    title: 'Waste Tracker',
                    description: 'Monitor your recycling habits',
                    color: Colors.orange,
                    isComingSoon: true,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Coming soon! 🚀'),
                          backgroundColor: AppColors.info,
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // ========== ECO PRODUCTS (COMING SOON) ==========
                  _FeatureCard(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Eco Products',
                    description: 'Discover sustainable products',
                    color: Colors.teal,
                    isComingSoon: true,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Coming soon! 🚀'),
                          backgroundColor: AppColors.info,
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // ========== COMMUNITY FORUM (COMING SOON) ==========
                  _FeatureCard(
                    icon: Icons.forum_outlined,
                    title: 'Community Forum',
                    description: 'Connect with eco-conscious people',
                    color: Colors.purple,
                    isComingSoon: true,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Coming soon! 🚀'),
                          backgroundColor: AppColors.info,
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== STAT CARD WIDGET ====================
/// Displays a statistic with icon, value, and title
/// Used for showing carbon saved, challenges completed, etc.
class _StatCard extends StatelessWidget {
  final IconData icon;      // Icon to display
  final String title;       // Title text (e.g., "Carbon Saved")
  final String value;       // Value to display (e.g., "120 kg")
  final Color color;        // Theme color for the card

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // Light background with border matching the color
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withAlpha(76),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Icon at top
          Icon(icon, size: 32, color: color),
          const SizedBox(height: 8),
          
          // Value (large, bold)
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          
          // Title (small, grey)
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ==================== FEATURE CARD WIDGET ====================
/// Clickable card for each app feature
/// Shows icon, title, description, and optional "Coming Soon" badge
class _FeatureCard extends StatelessWidget {
  final IconData icon;           // Icon representing the feature
  final String title;            // Feature name
  final String description;      // Short description
  final Color color;             // Theme color
  final bool isComingSoon;       // Show "Soon" badge?
  final VoidCallback onTap;      // Function to call when tapped

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    this.isComingSoon = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap, // Handle tap
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // ========== ICON SECTION ==========
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),

              // ========== TEXT SECTION ==========
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title row with optional "Soon" badge
                    Row(
                      children: [
                        // Feature title
                        Flexible(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis, // Prevent overflow
                          ),
                        ),
                        
                        // "Coming Soon" badge (if applicable)
                        if (isComingSoon) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.withAlpha(51),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Soon',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    
                    // Feature description
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),

              // ========== ARROW ICON ==========
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }
}