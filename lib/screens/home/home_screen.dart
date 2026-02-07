import 'package:flutter/material.dart';
import 'package:sustainable_living_app/screens/carbon/carbon_logs_screen.dart';
import 'package:sustainable_living_app/screens/certifications/certifications_list_screen.dart';
import 'package:sustainable_living_app/screens/eco_travel/eco_travel_list_screen.dart';
import 'package:sustainable_living_app/screens/energy_tips/energy_tips_list_screen.dart';
import 'package:sustainable_living_app/screens/recipes/recipes_list_screen.dart';
import 'package:sustainable_living_app/screens/waste/waste_logs_screen.dart';
import 'package:sustainable_living_app/services/auth_service.dart';
import 'package:sustainable_living_app/screens/auth/login_screen.dart';
import 'package:sustainable_living_app/screens/education/articles_list_screen.dart';
import 'package:sustainable_living_app/theme/app_colors.dart';
import 'package:sustainable_living_app/screens/products/products_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final user = authService.currentUser;
    final userName = user?.userMetadata?['full_name'] ?? 'User';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sustainable Living'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await authService.signOut();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.1),
                    Colors.white,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back,',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userName,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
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

            // Quick Stats (Placeholder)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.eco,
                      title: 'Carbon Saved',
                      value: '0 kg',
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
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

            // Features Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Features',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Educational Content (Active)
                  _FeatureCard(
                    icon: Icons.school,
                    title: 'Educational Content',
                    description: 'Learn about sustainability and climate',
                    color: AppColors.primary,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ArticlesListScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // Carbon Tracker
                  _FeatureCard(
                    icon: Icons.track_changes,
                    title: 'Carbon Footprint Tracker',
                    description: 'Track your daily carbon emissions',
                    color: Colors.blue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CarbonLogsScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // ========== WASTE TRACKER (ACTIVE) ==========
                  _FeatureCard(
                    icon: Icons.delete_outline,
                    title: 'Waste Tracker',
                    description: 'Monitor your recycling habits',
                    color: Colors.orange,
                    // Remove isComingSoon flag
                    onTap: () {
                      // Navigate to Waste Logs screen
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WasteLogsScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // ========== ECO PRODUCTS (ACTIVE) ==========
                  _FeatureCard(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Eco Products',
                    description: 'Discover sustainable products',
                    color: Colors.teal,
                    // Remove isComingSoon
                    onTap: () {
                      // Navigate to Products screen
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProductsListScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // ========== SUSTAINABLE RECIPES ==========

                  _FeatureCard(
                    icon: Icons.restaurant_menu,
                    title: 'Sustainable Recipes',
                    description: 'Plant-based meals with low carbon impact',
                    color: Colors.green,
                    isComingSoon: false, // Change to false
                    onTap: () {
                      // Update this navigation
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RecipesListScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  // ========== GREEN CERTIFICATIONS ==========
                  _FeatureCard(
                    icon: Icons.verified_outlined,
                    title: 'Green Certifications',
                    description: 'Learn about eco-labels and certifications',
                    color: Colors.blue,
                    isComingSoon: false, // Change to false
                    onTap: () {
                      // Update navigation
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CertificationsListScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  // ========== ENERGY CONSERVATION TIPS ==========
                  _FeatureCard(
                    icon: Icons.lightbulb_outline,
                    title: 'Energy Conservation Tips',
                    description: 'Save money and reduce your carbon footprint',
                    color: Colors.amber,
                    isComingSoon: false, // Change to false
                    onTap: () {
                      // Update navigation
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EnergyTipsListScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // ========== ECO-TRAVEL SUGGESTIONS ==========
                  _FeatureCard(
                    icon: Icons.flight_takeoff,
                    title: 'Eco-Travel Suggestions',
                    description:
                        'Discover sustainable destinations and accommodations',
                    color: Colors.cyan,
                    isComingSoon: false, // Change to false
                    onTap: () {
                      // Update navigation
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EcoTravelListScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // Community Forum (Coming Soon)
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

// Stat Card Widget
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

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
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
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

// Feature Card Widget
class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final bool isComingSoon;
  final VoidCallback onTap;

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
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (isComingSoon) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.withValues(alpha: 0.2),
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

              // Arrow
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
