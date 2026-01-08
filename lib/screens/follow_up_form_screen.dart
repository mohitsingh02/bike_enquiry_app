import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/enquiry_provider.dart';
import '../models/enquiry.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_dropdown.dart';

class FollowUpFormScreen extends StatefulWidget {
  final Enquiry enquiry;

  const FollowUpFormScreen({
    super.key,
    required this.enquiry,
  });

  @override
  State<FollowUpFormScreen> createState() => _FollowUpFormScreenState();
}

class _FollowUpFormScreenState extends State<FollowUpFormScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime _selectedDate = DateTime.now();
  String _notes = '';
  DateTime? _nextFollowUpDate;
  ContactMethod _contactMethod = ContactMethod.phone;
  FollowUpOutcome _outcome = FollowUpOutcome.interested;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Follow-up'),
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
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Customer Info Card
              _buildCustomerInfoCard(),
              const SizedBox(height: 24),
              
              // Follow-up Form
              const Text(
                'Follow-up Details',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Follow-up Date',
                      icon: Icons.calendar_today,
                      readOnly: true,
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime.now().subtract(const Duration(days: 365)),
                          lastDate: DateTime.now(),
                        );
                        if (date != null) {
                          setState(() => _selectedDate = date);
                        }
                      },
                      controller: TextEditingController(
                        text: DateFormat('yyyy-MM-dd').format(_selectedDate),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomDropdown(
                      label: 'Contact Method',
                      icon: Icons.phone,
                      items: ContactMethod.values.map((e) => e.label).toList(),
                      onChanged: (value) {
                        setState(() {
                          _contactMethod = ContactMethod.values.firstWhere(
                            (e) => e.label == value,
                          );
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              CustomDropdown(
                label: 'Outcome',
                icon: Icons.trending_up,
                items: FollowUpOutcome.values.map((e) => e.label).toList(),
                onChanged: (value) {
                  setState(() {
                    _outcome = FollowUpOutcome.values.firstWhere(
                      (e) => e.label == value,
                    );
                  });
                },
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Follow-up Notes *',
                icon: Icons.note,
                maxLines: 4,
                onChanged: (value) => _notes = value,
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Next Follow-up Date (Optional)',
                icon: Icons.calendar_today,
                readOnly: true,
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    setState(() => _nextFollowUpDate = date);
                  }
                },
                controller: TextEditingController(
                  text: _nextFollowUpDate != null
                      ? DateFormat('yyyy-MM-dd').format(_nextFollowUpDate!)
                      : '',
                ),
              ),
              const SizedBox(height: 24),
              
              // Quick Actions
              _buildQuickActions(),
              const SizedBox(height: 24),
              
              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Add Follow-up'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person, size: 16, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(
                      widget.enquiry.customerName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.phone, size: 14, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text(
                      widget.enquiry.phone,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ],
                ),
                if (widget.enquiry.email.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.email, size: 14, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(
                        widget.enquiry.email,
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                widget.enquiry.bikeModel,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                widget.enquiry.bikeCategory,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                'Status: ${widget.enquiry.status.label}',
                style: TextStyle(
                  color: Colors.blue.shade700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildQuickActionButton(
                'Price Inquiry',
                () {
                  setState(() {
                    _notes = 'Customer called to inquire about pricing and availability. Provided detailed information.';
                    _outcome = FollowUpOutcome.interested;
                  });
                },
              ),
              _buildQuickActionButton(
                'Test Ride',
                () {
                  setState(() {
                    _notes = 'Scheduled test ride for customer. Confirmed date and time.';
                    _outcome = FollowUpOutcome.interested;
                  });
                },
              ),
              _buildQuickActionButton(
                'Showroom Visit',
                () {
                  setState(() {
                    _notes = 'Customer visited showroom. Explained features and benefits. Provided brochure.';
                    _outcome = FollowUpOutcome.interested;
                  });
                },
              ),
              _buildQuickActionButton(
                'Sale Closed',
                () {
                  setState(() {
                    _notes = 'Customer finalized purchase. Completed documentation and payment process.';
                    _outcome = FollowUpOutcome.converted;
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton(String label, VoidCallback onTap) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: Text(label),
    );
  }

  void _submitForm() {
    if (_formKey.currentState?.validate() ?? false) {
      if (_notes.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please add follow-up notes')),
        );
        return;
      }

      final followUp = FollowUp(
        id: '',
        enquiryId: widget.enquiry.id,
        date: DateFormat('yyyy-MM-dd').format(_selectedDate),
        notes: _notes,
        nextFollowUpDate: _nextFollowUpDate != null
            ? DateFormat('yyyy-MM-dd').format(_nextFollowUpDate!)
            : null,
        contactMethod: _contactMethod,
        outcome: _outcome,
      );

      Provider.of<EnquiryProvider>(context, listen: false).addFollowUp(
        widget.enquiry.id,
        followUp,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Follow-up added successfully!')),
      );

      Navigator.pop(context);
    }
  }
}

