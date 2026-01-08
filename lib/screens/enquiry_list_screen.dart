import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/enquiry_provider.dart';
import '../models/enquiry.dart';
import '../widgets/enquiry_card.dart';
import 'follow_up_form_screen.dart';

class EnquiryListScreen extends StatefulWidget {
  const EnquiryListScreen({super.key});

  @override
  State<EnquiryListScreen> createState() => _EnquiryListScreenState();
}

class _EnquiryListScreenState extends State<EnquiryListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _statusFilter = 'all';
  String _typeFilter = 'all';
  bool _showFilters = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Enquiries'),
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
          final enquiries = _filterEnquiries(provider.enquiries);
          
          return Column(
            children: [
              // Search and Filter
              _buildSearchAndFilter(provider),
              
              // Enquiry List
              Expanded(
                child: enquiries.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: () async {
                          await Future.delayed(const Duration(seconds: 1));
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: enquiries.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: EnquiryCard(
                                enquiry: enquiries[index],
                                onStatusChanged: (status) {
                                  provider.updateEnquiryStatus(
                                    enquiries[index].id,
                                    status,
                                  );
                                },
                                onFollowUp: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => FollowUpFormScreen(
                                        enquiry: enquiries[index],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchAndFilter(EnquiryProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search enquiries...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          
          // Filter Toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  setState(() => _showFilters = !_showFilters);
                },
                icon: const Icon(Icons.filter_list),
                label: const Text('Filters'),
              ),
              Text(
                '${_filterEnquiries(provider.enquiries).length} of ${provider.enquiries.length}',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
          
          // Filter Options
          if (_showFilters) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _statusFilter,
                    decoration: InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('All Status')),
                      DropdownMenuItem(value: 'underProcess', child: Text('Processing')),
                      DropdownMenuItem(value: 'sold', child: Text('Sold')),
                      DropdownMenuItem(value: 'closed', child: Text('Closed')),
                    ],
                    onChanged: (value) {
                      setState(() => _statusFilter = value ?? 'all');
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _typeFilter,
                    decoration: InputDecoration(
                      labelText: 'Type',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('All Types')),
                      DropdownMenuItem(value: 'digital', child: Text('Digital')),
                      DropdownMenuItem(value: 'normal', child: Text('Walk-in')),
                    ],
                    onChanged: (value) {
                      setState(() => _typeFilter = value ?? 'all');
                    },
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  List<Enquiry> _filterEnquiries(List<Enquiry> enquiries) {
    return enquiries.where((enquiry) {
      // Search filter
      final searchTerm = _searchController.text.toLowerCase();
      final matchesSearch = searchTerm.isEmpty ||
          enquiry.customerName.toLowerCase().contains(searchTerm) ||
          enquiry.phone.contains(searchTerm) ||
          enquiry.bikeModel.toLowerCase().contains(searchTerm);
      
      // Status filter
      final matchesStatus = _statusFilter == 'all' ||
          enquiry.status.name == _statusFilter;
      
      // Type filter
      final matchesType = _typeFilter == 'all' ||
          enquiry.enquiryType.name == _typeFilter;
      
      return matchesSearch && matchesStatus && matchesType;
    }).toList();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No enquiries found',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

