import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/enquiry_provider.dart';
import '../models/enquiry.dart';
import '../widgets/stat_card.dart';
import '../widgets/pie_chart_widget.dart';
import '../widgets/bar_chart_widget.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade600, Colors.purple.shade600],
            ),
          ),
        ),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<EnquiryProvider>(
        builder: (context, provider, child) {
          final enquiries = provider.enquiries;
          final stats = _calculateStats(enquiries);
          
          return Column(
            children: [
              // Tab Navigation
              _buildTabNavigation(),
              
              // Tab Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _selectedTab == 0
                      ? _buildOverviewTab(stats, enquiries)
                      : _buildSourcesTab(enquiries),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTabNavigation() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton('Overview', 0),
          ),
          Expanded(
            child: _buildTabButton('Sources', 1),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    final isSelected = _selectedTab == index;
    return InkWell(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade600,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewTab(Map<String, dynamic> stats, List<Enquiry> enquiries) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // KPI Cards
        Row(
          children: [
            Expanded(
              child: StatCard(
                title: 'Conversion Rate',
                value: '${stats['conversionRate'].toStringAsFixed(1)}%',
                icon: Icons.track_changes,
                color: Colors.green,
                change: '+5.2%',
                trend: 'up',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                title: 'Total Revenue',
                value: _formatCurrency(stats['totalRevenue'] as double),
                icon: Icons.attach_money,
                color: Colors.blue,
                change: '+18%',
                trend: 'up',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatCard(
                title: 'Avg Deal Size',
                value: _formatCurrency(stats['avgDealSize'] as double),
                icon: Icons.trending_up,
                color: Colors.purple,
                change: '+12%',
                trend: 'up',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                title: 'Digital Conv.',
                value: '${stats['digitalConversion'].toStringAsFixed(1)}%',
                icon: Icons.smartphone,
                color: Colors.orange,
                change: 'vs ${stats['normalConversion'].toStringAsFixed(1)}%',
                trend: (stats['digitalConversion'] as double) > (stats['normalConversion'] as double) ? 'up' : 'down',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // Status Distribution
        _buildStatusDistributionCard(enquiries),
        const SizedBox(height: 16),
        
        // Monthly Trend
        _buildMonthlyTrendCard(),
        const SizedBox(height: 16),
        
        // Key Insights
        _buildKeyInsightsCard(stats),
      ],
    );
  }

  Widget _buildStatusDistributionCard(List<Enquiry> enquiries) {
    final statusData = [
      {
        'name': 'Processing',
        'value': enquiries.where((e) => e.status == EnquiryStatus.underProcess).length,
        'color': Colors.orange,
      },
      {
        'name': 'Sold',
        'value': enquiries.where((e) => e.status == EnquiryStatus.sold).length,
        'color': Colors.green,
      },
      {
        'name': 'Closed',
        'value': enquiries.where((e) => e.status == EnquiryStatus.closed).length,
        'color': Colors.red,
      },
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Enquiry Distribution',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 100,
                height: 100,
                child: PieChartWidget(
                  data: statusData.map((d) => {
                    'value': d['value'] as int,
                    'color': d['color'] as Color,
                  }).toList(),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: statusData.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: item['color'] as Color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                item['name'] as String,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                          Text(
                            '${item['value']}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyTrendCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '6 Month Trend',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: BarChartWidget(
              data: [
                {'month': 'Aug', 'enquiries': 18, 'sales': 6},
                {'month': 'Sep', 'enquiries': 22, 'sales': 8},
                {'month': 'Oct', 'enquiries': 28, 'sales': 12},
                {'month': 'Nov', 'enquiries': 25, 'sales': 9},
                {'month': 'Dec', 'enquiries': 30, 'sales': 14},
                {'month': 'Jan', 'enquiries': 25, 'sales': 10},
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyInsightsCard(Map<String, dynamic> stats) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Key Insights',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildInsightItem(
            'Best Performing Source',
            'Website with ${stats['bestSourceConversion'].toStringAsFixed(1)}% conversion',
            Colors.blue,
          ),
          const SizedBox(height: 12),
          _buildInsightItem(
            'Digital vs Walk-in',
            'Digital enquiries convert ${(stats['digitalConversion'] as double) > (stats['normalConversion'] as double) ? 'better' : 'lower'} at ${stats['digitalConversion'].toStringAsFixed(1)}%',
            Colors.green,
          ),
          const SizedBox(height: 12),
          _buildInsightItem(
            'Revenue Trend',
            'Monthly revenue increased by 18% compared to last period',
            Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildInsightItem(String title, String description, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSourcesTab(List<Enquiry> enquiries) {
    final sourceData = _calculateSourcePerformance(enquiries);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Source Performance Chart
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Top Sources',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: _buildSourceBarChart(sourceData.take(5).toList()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        
        // Source Details
        ...sourceData.take(5).map((source) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        source['source'] as String,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: (source['conversion'] as double) > 30
                              ? Colors.green.shade50
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${(source['conversion'] as double).toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: (source['conversion'] as double) > 30
                                ? Colors.green.shade700
                                : Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Enquiries',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '${source['total']}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sales',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '${source['sold']}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Revenue',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              _formatCurrency(source['revenue'] as double),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Map<String, dynamic> _calculateStats(List<Enquiry> enquiries) {
    final total = enquiries.length;
    final sold = enquiries.where((e) => e.status == EnquiryStatus.sold).length;
    final conversionRate = total > 0 ? (sold / total) * 100 : 0.0;
    
    final digital = enquiries.where((e) => e.enquiryType == EnquiryType.digital).toList();
    final normal = enquiries.where((e) => e.enquiryType == EnquiryType.normal).toList();
    
    final digitalConversion = digital.isNotEmpty
        ? (digital.where((e) => e.status == EnquiryStatus.sold).length / digital.length) * 100
        : 0.0;
    final normalConversion = normal.isNotEmpty
        ? (normal.where((e) => e.status == EnquiryStatus.sold).length / normal.length) * 100
        : 0.0;
    
    final totalRevenue = enquiries
        .where((e) => e.status == EnquiryStatus.sold)
        .fold(0.0, (sum, e) => sum + (e.saleAmount ?? 0));
    final avgDealSize = sold > 0 ? totalRevenue / sold : 0.0;
    
    final sourceData = _calculateSourcePerformance(enquiries);
    final bestSource = sourceData.isNotEmpty ? sourceData.first : null;
    
    return {
      'conversionRate': conversionRate,
      'totalRevenue': totalRevenue,
      'avgDealSize': avgDealSize,
      'digitalConversion': digitalConversion,
      'normalConversion': normalConversion,
      'bestSourceConversion': bestSource?['conversion'] ?? 0.0,
    };
  }

  List<Map<String, dynamic>> _calculateSourcePerformance(List<Enquiry> enquiries) {
    final Map<String, Map<String, dynamic>> sourceMap = {};
    
    for (final enquiry in enquiries) {
      final source = enquiry.source.isEmpty ? 'Unknown' : enquiry.source;
      if (!sourceMap.containsKey(source)) {
        sourceMap[source] = {
          'source': source,
          'total': 0,
          'sold': 0,
          'revenue': 0.0,
        };
      }
      
      sourceMap[source]!['total'] = (sourceMap[source]!['total'] as int) + 1;
      
      if (enquiry.status == EnquiryStatus.sold) {
        sourceMap[source]!['sold'] = (sourceMap[source]!['sold'] as int) + 1;
        sourceMap[source]!['revenue'] = 
            (sourceMap[source]!['revenue'] as double) + (enquiry.saleAmount ?? 0);
      }
    }
    
    return sourceMap.values.map((data) {
      final total = data['total'] as int;
      final sold = data['sold'] as int;
      return {
        ...data,
        'conversion': total > 0 ? (sold / total) * 100 : 0.0,
      };
    }).toList()
      ..sort((a, b) => (b['total'] as int).compareTo(a['total'] as int));
  }

  String _formatCurrency(double amount) {
    return NumberFormat.currency(
      symbol: '₹',
      decimalDigits: 0,
    ).format(amount);
  }

  Widget _buildSourceBarChart(List<Map<String, dynamic>> sourceData) {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: sourceData.isEmpty 
            ? 10 
            : (sourceData.map((s) => s['total'] as int).reduce((a, b) => a > b ? a : b) * 1.2).toDouble(),
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          show: true,
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < sourceData.length) {
                  final source = sourceData[index]['source'] as String;
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      source.length > 8 ? source.substring(0, 8) : source,
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: sourceData.asMap().entries.map((entry) {
          final index = entry.key;
          final source = entry.value;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: (source['total'] as int).toDouble(),
                color: Colors.grey.shade300,
                width: 16,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              ),
              BarChartRodData(
                toY: (source['sold'] as int).toDouble(),
                color: Colors.green,
                width: 16,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

