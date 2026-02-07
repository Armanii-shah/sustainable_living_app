import 'package:flutter/material.dart';
import 'package:sustainable_living_app/models/eco_travel.dart';
import 'package:sustainable_living_app/services/eco_travel_service.dart';
import 'package:sustainable_living_app/screens/eco_travel/eco_travel_detail_screen.dart';
import 'package:sustainable_living_app/theme/app_colors.dart';

/// Eco-Travel List Screen
/// Displays catalog of sustainable travel options
class EcoTravelListScreen extends StatefulWidget {
  const EcoTravelListScreen({super.key});

  @override
  State<EcoTravelListScreen> createState() => _EcoTravelListScreenState();
}

class _EcoTravelListScreenState extends State<EcoTravelListScreen> {
  final EcoTravelService _travelService = EcoTravelService();
  final TextEditingController _searchController = TextEditingController();

  List<EcoTravel> _options = [];
  List<EcoTravel> _filteredOptions = [];
  List<String> _types = ['All'];
  bool _isLoading = true;
  String _selectedType = 'All';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Load travel options and types from database
  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      // Load all options
      final options = await _travelService.getAllOptions();
      
      // Load types
      final types = await _travelService.getTypes();

      setState(() {
        _options = options;
        _filteredOptions = options;
        _types = ['All', ...types];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading data: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  /// Search options by name or location
  void _searchOptions(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredOptions = _selectedType == 'All'
            ? _options
            : _options.where((o) => o.type == _selectedType).toList();
      } else {
        _filteredOptions = _options
            .where((option) =>
                option.name.toLowerCase().contains(query.toLowerCase()) ||
                option.location.toLowerCase().contains(query.toLowerCase()) ||
                option.country.toLowerCase().contains(query.toLowerCase()))
            .where((option) =>
                _selectedType == 'All' || option.type == _selectedType)
            .toList();
      }
    });
  }

  /// Filter options by type
  void _filterByType(String type) {
    setState(() {
      _selectedType = type;
      _searchController.clear();

      if (type == 'All') {
        _filteredOptions = _options;
      } else {
        _filteredOptions = _options.where((o) => o.type == type).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eco-Travel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: Column(
        children: [
          // ========== SEARCH BAR ==========
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search destinations...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _searchOptions('');
                        },
                      )
                    : null,
              ),
              onChanged: _searchOptions,
            ),
          ),

          // ========== TYPE FILTER ==========
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _types.length,
              itemBuilder: (context, index) {
                final type = _types[index];
                final isSelected = _selectedType == type;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(type),
                    selected: isSelected,
                    onSelected: (selected) {
                      _filterByType(type);
                    },
                    backgroundColor: Colors.grey[200],
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // ========== OPTIONS LIST ==========
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredOptions.isEmpty
                    ? _EmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredOptions.length,
                          itemBuilder: (context, index) {
                            final option = _filteredOptions[index];
                            return _TravelOptionCard(option: option);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

// ==================== TRAVEL OPTION CARD WIDGET ====================
/// Card displaying a single travel option
class _TravelOptionCard extends StatelessWidget {
  final EcoTravel option;

  const _TravelOptionCard({required this.option});

  Color _getCarbonImpactColor() {
    switch (option.carbonImpact.toLowerCase()) {
      case 'very low':
        return Colors.green;
      case 'low':
        return Colors.lightGreen;
      case 'moderate':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EcoTravelDetailScreen(travel: option),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ========== IMAGE ==========
            Container(
              height: 150,
              width: double.infinity,
              color: Colors.grey[200],
              child: option.imageUrl != null
                  ? Image.network(
                      option.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _PlaceholderImage(type: option.type);
                      },
                    )
                  : _PlaceholderImage(type: option.type),
            ),

            // ========== INFO ==========
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Type badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(option.getTypeIcon(), size: 14, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          option.type,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Name
                  Text(
                    option.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Location
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          option.getFullLocation(),
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Description preview
                  Text(
                    option.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Bottom row
                  Row(
                    children: [
                      // Rating
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber.withAlpha(25),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              option.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Carbon impact
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getCarbonImpactColor().withAlpha(25),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Text(
                              option.getCarbonImpactIcon(),
                              style: const TextStyle(fontSize: 12),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              option.carbonImpact,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _getCarbonImpactColor(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),

                      // Price range
                      Text(
                        option.priceRange,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== PLACEHOLDER IMAGE WIDGET ====================
class _PlaceholderImage extends StatelessWidget {
  final String type;

  const _PlaceholderImage({required this.type});

  IconData _getTypeIcon() {
    if (type.contains('Hotel')) return Icons.hotel;
    if (type.contains('Eco-Lodge')) return Icons.cottage;
    if (type.contains('Hostel')) return Icons.home;
    if (type.contains('Transportation')) return Icons.train;
    if (type.contains('Safari')) return Icons.terrain;
    return Icons.flight;
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        _getTypeIcon(),
        size: 60,
        color: AppColors.primary.withAlpha(128),
      ),
    );
  }
}

// ==================== EMPTY STATE WIDGET ====================
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.flight_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No travel options found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}