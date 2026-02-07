import 'package:flutter/material.dart';
import 'package:sustainable_living_app/models/carbon_log.dart';
import 'package:sustainable_living_app/services/carbon_service.dart';
import 'package:sustainable_living_app/screens/carbon/add_carbon_log_screen.dart';
import 'package:sustainable_living_app/theme/app_colors.dart';
import 'package:intl/intl.dart';

/// Carbon Logs Screen
/// Displays all carbon tracking entries with stats
class CarbonLogsScreen extends StatefulWidget {
  const CarbonLogsScreen({super.key});

  @override
  State<CarbonLogsScreen> createState() => _CarbonLogsScreenState();
}

class _CarbonLogsScreenState extends State<CarbonLogsScreen> {
  final CarbonService _carbonService = CarbonService();

  List<CarbonLog> _carbonLogs = [];
  bool _isLoading = true;
  double _weeklyTotal = 0.0;
  double _monthlyTotal = 0.0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// Load carbon logs and statistics from database
  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      // Load all carbon logs
      final logs = await _carbonService.getAllCarbonLogs();
      
      // Load statistics
      final weeklyTotal = await _carbonService.getWeeklyTotal();
      final monthlyTotal = await _carbonService.getMonthlyTotal();

      setState(() {
        _carbonLogs = logs;
        _weeklyTotal = weeklyTotal;
        _monthlyTotal = monthlyTotal;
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

  /// Navigate to add carbon log screen
  Future<void> _navigateToAddLog() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddCarbonLogScreen(),
      ),
    );

    // Reload data if a log was added
    if (result == true) {
      _loadData();
    }
  }

  /// Navigate to edit carbon log screen
  Future<void> _navigateToEditLog(CarbonLog log) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddCarbonLogScreen(carbonLog: log),
      ),
    );

    // Reload data if a log was updated
    if (result == true) {
      _loadData();
    }
  }

  /// Delete a carbon log with confirmation
  Future<void> _deleteLog(CarbonLog log) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Log'),
        content: Text(
          'Delete carbon log for ${DateFormat('MMM dd, yyyy').format(log.date)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      // Delete from database
      await _carbonService.deleteCarbonLog(log.id!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Log deleted ✅'),
            backgroundColor: AppColors.success,
          ),
        );

        // Reload data
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting log: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carbon Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      
      // ========== FLOATING ACTION BUTTON ==========
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddLog,
        icon: const Icon(Icons.add),
        label: const Text('Add Log'),
        backgroundColor: AppColors.primary,
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // ========== STATISTICS SECTION ==========
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.blue.withAlpha(25),
                        Colors.white,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Your Carbon Impact',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Stats cards row
                      Row(
                        children: [
                          // Weekly total
                          Expanded(
                            child: _StatCard(
                              title: 'This Week',
                              value: _weeklyTotal.toStringAsFixed(1),
                              unit: 'kg CO₂',
                              icon: Icons.calendar_view_week,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          
                          // Monthly total
                          Expanded(
                            child: _StatCard(
                              title: 'This Month',
                              value: _monthlyTotal.toStringAsFixed(1),
                              unit: 'kg CO₂',
                              icon: Icons.calendar_month,
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // ========== CARBON LOGS LIST ==========
                Expanded(
                  child: _carbonLogs.isEmpty
                      ? _EmptyState(onAddPressed: _navigateToAddLog)
                      : RefreshIndicator(
                          onRefresh: _loadData,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _carbonLogs.length,
                            itemBuilder: (context, index) {
                              final log = _carbonLogs[index];
                              return _CarbonLogCard(
                                log: log,
                                onTap: () => _navigateToEditLog(log),
                                onDelete: () => _deleteLog(log),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}

// ==================== STAT CARD WIDGET ====================
/// Displays a statistic (weekly or monthly total)
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withAlpha(76),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 28, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            unit,
            style: TextStyle(
              fontSize: 11,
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

// ==================== CARBON LOG CARD WIDGET ====================
/// Card displaying a single carbon log entry
class _CarbonLogCard extends StatelessWidget {
  final CarbonLog log;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _CarbonLogCard({
    required this.log,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ========== DATE AND TOTAL ==========
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Date
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 18,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DateFormat('EEEE, MMM dd').format(log.date),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  
                  // Total
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${log.totalKg.toStringAsFixed(1)} kg CO₂',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ========== CARBON BREAKDOWN ==========
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  if (log.transportKg > 0)
                    _CarbonChip(
                      label: 'Transport',
                      value: log.transportKg,
                      icon: Icons.directions_car,
                      color: Colors.blue,
                    ),
                  if (log.energyKg > 0)
                    _CarbonChip(
                      label: 'Energy',
                      value: log.energyKg,
                      icon: Icons.electric_bolt,
                      color: Colors.orange,
                    ),
                  if (log.foodKg > 0)
                    _CarbonChip(
                      label: 'Food',
                      value: log.foodKg,
                      icon: Icons.restaurant,
                      color: Colors.green,
                    ),
                ],
              ),

              // ========== NOTES ==========
              if (log.notes != null && log.notes!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.note,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          log.notes!,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 8),

              // ========== ACTION BUTTONS ==========
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: onTap,
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                  ),
                  TextButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete, size: 16),
                    label: const Text('Delete'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                    ),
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

// ==================== CARBON CHIP WIDGET ====================
/// Small chip showing carbon category and amount
class _CarbonChip extends StatelessWidget {
  final String label;
  final double value;
  final IconData icon;
  final Color color;

  const _CarbonChip({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${value.toStringAsFixed(1)}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}

// ==================== EMPTY STATE WIDGET ====================
/// Shows when no carbon logs exist
class _EmptyState extends StatelessWidget {
  final VoidCallback onAddPressed;

  const _EmptyState({required this.onAddPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.co2,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No carbon logs yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start tracking your carbon footprint!',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onAddPressed,
            icon: const Icon(Icons.add),
            label: const Text('Add First Log'),
          ),
        ],
      ),
    );
  }
}