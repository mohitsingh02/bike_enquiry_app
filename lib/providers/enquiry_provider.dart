import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/enquiry.dart';
import '../utils/storage.dart';
import '../data/mock_data.dart';

class EnquiryProvider with ChangeNotifier {
  List<Enquiry> _enquiries = [];
  List<FollowUp> _followUps = [];
  bool _isLoading = false;

  List<Enquiry> get enquiries => _enquiries;
  List<FollowUp> get followUps => _followUps;
  bool get isLoading => _isLoading;

  EnquiryProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    _isLoading = true;
    notifyListeners();

    // Load from storage
    final savedEnquiries = Storage.loadEnquiries();
    final savedFollowUps = Storage.loadFollowUps();

    if (savedEnquiries != null && savedEnquiries.isNotEmpty) {
      _enquiries = savedEnquiries;
    } else {
      _enquiries = List.from(mockEnquiries);
      await Storage.saveEnquiries(_enquiries);
    }

    if (savedFollowUps != null && savedFollowUps.isNotEmpty) {
      _followUps = savedFollowUps;
    } else {
      _followUps = List.from(mockFollowUps);
      await Storage.saveFollowUps(_followUps);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addEnquiry(Enquiry enquiry) async {
    final newEnquiry = Enquiry(
      id: const Uuid().v4(),
      customerName: enquiry.customerName,
      email: enquiry.email,
      phone: enquiry.phone,
      bikeModel: enquiry.bikeModel,
      bikeCategory: enquiry.bikeCategory,
      enquiryType: enquiry.enquiryType,
      status: EnquiryStatus.underProcess,
      source: enquiry.source,
      budget: enquiry.budget,
      createdAt: DateTime.now().toIso8601String().split('T')[0],
      notes: enquiry.notes,
      expectedDelivery: enquiry.expectedDelivery,
    );

    _enquiries.insert(0, newEnquiry);
    await Storage.saveEnquiries(_enquiries);
    notifyListeners();
  }

  Future<void> updateEnquiry(String id, Enquiry updatedEnquiry) async {
    final index = _enquiries.indexWhere((e) => e.id == id);
    if (index != -1) {
      _enquiries[index] = updatedEnquiry;
      await Storage.saveEnquiries(_enquiries);
      notifyListeners();
    }
  }

  Future<void> updateEnquiryStatus(String id, EnquiryStatus status) async {
    final index = _enquiries.indexWhere((e) => e.id == id);
    if (index != -1) {
      _enquiries[index] = _enquiries[index].copyWith(status: status);
      await Storage.saveEnquiries(_enquiries);
      notifyListeners();
    }
  }

  Future<void> addFollowUp(String enquiryId, FollowUp followUp) async {
    final newFollowUp = FollowUp(
      id: const Uuid().v4(),
      enquiryId: enquiryId,
      date: followUp.date,
      notes: followUp.notes,
      nextFollowUpDate: followUp.nextFollowUpDate,
      contactMethod: followUp.contactMethod,
      outcome: followUp.outcome,
    );

    _followUps.add(newFollowUp);

    // Update enquiry's last follow-up date and status
    final enquiryIndex = _enquiries.indexWhere((e) => e.id == enquiryId);
    if (enquiryIndex != -1) {
      EnquiryStatus newStatus = _enquiries[enquiryIndex].status;
      if (followUp.outcome == FollowUpOutcome.converted) {
        newStatus = EnquiryStatus.sold;
      } else if (followUp.outcome == FollowUpOutcome.notInterested) {
        newStatus = EnquiryStatus.closed;
      }

      _enquiries[enquiryIndex] = _enquiries[enquiryIndex].copyWith(
        lastFollowUp: followUp.date,
        status: newStatus,
      );
    }

    await Storage.saveFollowUps(_followUps);
    await Storage.saveEnquiries(_enquiries);
    notifyListeners();
  }

  DashboardStats getDashboardStats() {
    final total = _enquiries.length;
    final underProcess = _enquiries.where((e) => e.status == EnquiryStatus.underProcess).length;
    final closed = _enquiries.where((e) => e.status == EnquiryStatus.closed).length;
    final sold = _enquiries.where((e) => e.status == EnquiryStatus.sold).length;
    const conversionRate = 0.00;
    final digital = _enquiries.where((e) => e.enquiryType == EnquiryType.digital).length;
    final normal = _enquiries.where((e) => e.enquiryType == EnquiryType.normal).length;
    
    final revenue = _enquiries
        .where((e) => e.status == EnquiryStatus.sold)
        .fold(0.0, (sum, e) => sum + (e.saleAmount ?? 0));

    return DashboardStats(
      totalEnquiries: total,
      underProcess: underProcess,
      closed: closed,
      sold: sold,
      conversionRate: conversionRate,
      digitalEnquiries: digital,
      normalEnquiries: normal,
      monthlyRevenue: revenue,
    );
  }

  List<FollowUp> getFollowUpsForEnquiry(String enquiryId) {
    return _followUps.where((f) => f.enquiryId == enquiryId).toList();
  }
}

