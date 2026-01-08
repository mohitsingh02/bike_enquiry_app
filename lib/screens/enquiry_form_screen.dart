import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/enquiry_provider.dart';
import '../models/enquiry.dart';
import '../data/mock_data.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_dropdown.dart';

class EnquiryFormScreen extends StatefulWidget {
  const EnquiryFormScreen({super.key});

  @override
  State<EnquiryFormScreen> createState() => _EnquiryFormScreenState();
}

class _EnquiryFormScreenState extends State<EnquiryFormScreen> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();
  
  String _customerName = '';
  String _email = '';
  String _phone = '';
  String _bikeModel = '';
  String _bikeCategory = '';
  EnquiryType _enquiryType = EnquiryType.digital;
  String _source = '';
  String _budget = '';
  String _notes = '';
  String? _expectedDelivery;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Enquiry'),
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
        child: Column(
          children: [
            // Progress Indicator
            _buildProgressIndicator(),
            
            // Form Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: _buildStepContent(),
              ),
            ),
            
            // Navigation Buttons
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          _buildStepIndicator(1, 'Customer'),
          _buildStepLine(),
          _buildStepIndicator(2, 'Bike'),
          _buildStepLine(),
          _buildStepIndicator(3, 'Details'),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(int step, String label) {
    final isActive = _currentStep + 1 >= step;
    final isCompleted = _currentStep + 1 > step;
    
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isActive ? Colors.blue : Colors.grey.shade300,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: isCompleted
                  ? const Icon(Icons.check, color: Colors.white, size: 20)
                  : Text(
                      step.toString(),
                      style: TextStyle(
                        color: isActive ? Colors.white : Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isActive ? Colors.blue : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepLine() {
    return Container(
      height: 2,
      width: 20,
      color: _currentStep > 0 ? Colors.blue : Colors.grey.shade300,
      margin: const EdgeInsets.only(bottom: 16),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildStep1();
      case 1:
        return _buildStep2();
      case 2:
        return _buildStep3();
      default:
        return _buildStep1();
    }
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Customer Details',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        CustomTextField(
          label: 'Customer Name *',
          icon: Icons.person,
          onChanged: (value) => _customerName = value,
          validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Phone Number *',
          icon: Icons.phone,
          keyboardType: TextInputType.phone,
          onChanged: (value) => _phone = value,
          validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Email (Optional)',
          icon: Icons.email,
          keyboardType: TextInputType.emailAddress,
          onChanged: (value) => _email = value,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Budget (₹)',
          icon: Icons.attach_money,
          keyboardType: TextInputType.number,
          onChanged: (value) => _budget = value,
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bike Information',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        CustomDropdown(
          label: 'Bike Model *',
          icon: Icons.two_wheeler,
          items: bikeModels,
          onChanged: (value) => _bikeModel = value ?? '',
          validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
        ),
        const SizedBox(height: 16),
        CustomDropdown(
          label: 'Category',
          icon: Icons.category,
          items: bikeCategories,
          onChanged: (value) => _bikeCategory = value ?? '',
        ),
        const SizedBox(height: 16),
        const Text(
          'Enquiry Type *',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildEnquiryTypeOption(
                'Digital',
                EnquiryType.digital,
                Icons.smartphone,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildEnquiryTypeOption(
                'Walk-in',
                EnquiryType.normal,
                Icons.store,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Expected Delivery',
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
              setState(() {
                _expectedDelivery = DateFormat('yyyy-MM-dd').format(date);
              });
            }
          },
          controller: TextEditingController(
            text: _expectedDelivery != null
                ? DateFormat('yyyy-MM-dd').format(DateTime.parse(_expectedDelivery!))
                : '',
          ),
        ),
      ],
    );
  }

  Widget _buildEnquiryTypeOption(String label, EnquiryType type, IconData icon) {
    final isSelected = _enquiryType == type;
    return InkWell(
      onTap: () => setState(() => _enquiryType = type),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade50 : Colors.grey.shade100,
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey.shade300,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.blue : Colors.grey,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.blue : Colors.grey,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep3() {
    final digitalSources = [
      'Website',
      'Facebook Ad',
      'Instagram',
      'Google Ads',
      'WhatsApp',
      'Online Referral',
    ];
    final normalSources = [
      'Walk-in',
      'Referral',
      'Newspaper Ad',
      'Radio',
      'Showroom Event',
    ];
    final sources = _enquiryType == EnquiryType.digital ? digitalSources : normalSources;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Final Details',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        CustomDropdown(
          label: 'Source',
          icon: Icons.source,
          items: sources,
          onChanged: (value) => _source = value ?? '',
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Notes',
          icon: Icons.note,
          maxLines: 4,
          onChanged: (value) => _notes = value,
        ),
        const SizedBox(height: 24),
        _buildSummaryCard(),
      ],
    );
  }

  Widget _buildSummaryCard() {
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
            'Summary',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildSummaryRow('Customer:', _customerName),
          _buildSummaryRow('Phone:', _phone),
          _buildSummaryRow('Bike:', _bikeModel),
          _buildSummaryRow('Type:', _enquiryType.label),
          if (_budget.isNotEmpty)
            _buildSummaryRow('Budget:', '₹$_budget'),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() => _currentStep--);
                },
                child: const Text('Back'),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _canProceed() ? _handleNext : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(_currentStep == 2 ? 'Submit' : 'Next'),
            ),
          ),
        ],
      ),
    );
  }

  bool _canProceed() {
    switch (_currentStep) {
      case 0:
        return _customerName.isNotEmpty && _phone.isNotEmpty;
      case 1:
        return _bikeModel.isNotEmpty;
      case 2:
        return true;
      default:
        return false;
    }
  }

  void _handleNext() {
    if (_currentStep < 2) {
      // setState(() => _currentStep++;
    } else {
      _submitForm();
    }
  }

  void _submitForm() {
    if (_formKey.currentState?.validate() ?? false) {
      final enquiry = Enquiry(
        id: '',
        customerName: _customerName,
        email: _email,
        phone: _phone,
        bikeModel: _bikeModel,
        bikeCategory: _bikeCategory,
        enquiryType: _enquiryType,
        status: EnquiryStatus.underProcess,
        source: _source,
        budget: double.tryParse(_budget) ?? 0,
        createdAt: DateTime.now().toIso8601String().split('T')[0],
        notes: _notes,
        expectedDelivery: _expectedDelivery,
      );

      Provider.of<EnquiryProvider>(context, listen: false).addEnquiry(enquiry);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enquiry added successfully!')),
      );
      
      // Reset form
      _resetForm();
    }
  }

  void _resetForm() {
    setState(() {
      _currentStep = 0;
      _customerName = '';
      _email = '';
      _phone = '';
      _bikeModel = '';
      _bikeCategory = '';
      _enquiryType = EnquiryType.digital;
      _source = '';
      _budget = '';
      _notes = '';
      _expectedDelivery = null;
    });
  }
}

