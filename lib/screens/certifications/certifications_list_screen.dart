import 'package:flutter/material.dart';
import 'package:sustainable_living_app/models/certification.dart';
import 'package:sustainable_living_app/services/certification_service.dart';
import 'package:sustainable_living_app/screens/certifications/certification_detail_screen.dart';
import 'package:sustainable_living_app/theme/app_colors.dart';

class CertificationsListScreen extends StatefulWidget {
  const CertificationsListScreen({super.key});

  @override
  State<CertificationsListScreen> createState() =>
      _CertificationsListScreenState();
}

class _CertificationsListScreenState extends State<CertificationsListScreen> {
  final CertificationService _certificationService = CertificationService();
  final TextEditingController _searchController = TextEditingController();

  List<Certification> _certifications = [];
  List<Certification> _filteredCertifications = [];
  bool _isLoading = true;
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Social & Environmental',
    'Food & Agriculture',
    'Electronics & Appliances',
    'Environmental',
    'Business Standards'
  ];

  @override
  void initState() {
    super.initState();
    _loadCertifications();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCertifications() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final certifications =
          await _certificationService.getAllCertifications();
      setState(() {
        _certifications = certifications;
        _filteredCertifications = certifications;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading certifications: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _filterCertifications(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCertifications = _selectedCategory == 'All'
            ? _certifications
            : _certifications
                .where((c) => c.category == _selectedCategory)
                .toList();
      } else {
        _filteredCertifications = _certifications
            .where((cert) =>
                (cert.name.toLowerCase().contains(query.toLowerCase()) ||
                    cert.shortDescription
                        .toLowerCase()
                        .contains(query.toLowerCase())) &&
                (_selectedCategory == 'All' ||
                    cert.category == _selectedCategory))
            .toList();
      }
    });
  }

  void _filterByCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _searchController.clear();

      if (category == 'All') {
        _filteredCertifications = _certifications;
      } else {
        _filteredCertifications =
            _certifications.where((c) => c.category == category).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Green Certifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCertifications,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search certifications...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _filterCertifications('');
                        },
                      )
                    : null,
              ),
              onChanged: _filterCertifications,
            ),
          ),

          // Category Filter
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(
                      category == 'Social & Environmental'
                          ? 'Social'
                          : category == 'Food & Agriculture'
                              ? 'Food'
                              : category == 'Electronics & Appliances'
                                  ? 'Electronics'
                                  : category == 'Business Standards'
                                      ? 'Business'
                                      : category,
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      _filterByCategory(category);
                    },
                    backgroundColor: Colors.grey[200],
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // Info Banner
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Learn what eco-labels mean when shopping',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[800],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Certifications List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredCertifications.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.verified_outlined,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No certifications found',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadCertifications,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredCertifications.length,
                          itemBuilder: (context, index) {
                            final certification =
                                _filteredCertifications[index];
                            return _CertificationCard(
                                certification: certification);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

// Certification Card Widget
class _CertificationCard extends StatelessWidget {
  final Certification certification;

  const _CertificationCard({required this.certification});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  CertificationDetailScreen(certification: certification),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon & Category Badge
              Row(
                children: [
                  // Large Emoji Icon
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: certification.getCategoryColor().withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        certification.iconEmoji,
                        style: const TextStyle(fontSize: 32),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Category & Rating
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: certification.getCategoryColor()
                                .withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            certification.category,
                            style: TextStyle(
                              color: certification.getCategoryColor(),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.star,
                              size: 14,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              certification.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              certification.getTrustLevel(),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Certification Name
              Text(
                certification.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),

              // Short Description
              Text(
                certification.shortDescription,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),

              // Learn More
              Row(
                children: [
                  const Spacer(),
                  Text(
                    'Learn more',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}