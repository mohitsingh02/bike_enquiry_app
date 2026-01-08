enum EnquiryStatus {
  underProcess('Under Process'),
  closed('Closed'),
  sold('Sold');

  const EnquiryStatus(this.label);
  final String label;
}

enum EnquiryType {
  digital('Digital'),
  normal('Normal');

  const EnquiryType(this.label);
  final String label;
}

class Enquiry {
  final String id;
  final String customerName;
  final String email;
  final String phone;
  final String bikeModel;
  final String bikeCategory;
  final EnquiryType enquiryType;
  final EnquiryStatus status;
  final String source;
  final double budget;
  final String createdAt;
  final String? lastFollowUp;
  final String notes;
  final String? expectedDelivery;
  final double? saleAmount;

  Enquiry({
    required this.id,
    required this.customerName,
    required this.email,
    required this.phone,
    required this.bikeModel,
    required this.bikeCategory,
    required this.enquiryType,
    required this.status,
    required this.source,
    required this.budget,
    required this.createdAt,
    this.lastFollowUp,
    required this.notes,
    this.expectedDelivery,
    this.saleAmount,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerName': customerName,
      'email': email,
      'phone': phone,
      'bikeModel': bikeModel,
      'bikeCategory': bikeCategory,
      'enquiryType': enquiryType.name,
      'status': status.name,
      'source': source,
      'budget': budget,
      'createdAt': createdAt,
      'lastFollowUp': lastFollowUp,
      'notes': notes,
      'expectedDelivery': expectedDelivery,
      'saleAmount': saleAmount,
    };
  }

  factory Enquiry.fromJson(Map<String, dynamic> json) {
    return Enquiry(
      id: json['id'] as String,
      customerName: json['customerName'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      bikeModel: json['bikeModel'] as String,
      bikeCategory: json['bikeCategory'] as String,
      enquiryType: EnquiryType.values.firstWhere(
        (e) => e.name == json['enquiryType'],
        orElse: () => EnquiryType.digital,
      ),
      status: EnquiryStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => EnquiryStatus.underProcess,
      ),
      source: json['source'] as String,
      budget: (json['budget'] as num).toDouble(),
      createdAt: json['createdAt'] as String,
      lastFollowUp: json['lastFollowUp'] as String?,
      notes: json['notes'] as String,
      expectedDelivery: json['expectedDelivery'] as String?,
      saleAmount: json['saleAmount'] != null 
          ? (json['saleAmount'] as num).toDouble() 
          : null,
    );
  }

  Enquiry copyWith({
    String? id,
    String? customerName,
    String? email,
    String? phone,
    String? bikeModel,
    String? bikeCategory,
    EnquiryType? enquiryType,
    EnquiryStatus? status,
    String? source,
    double? budget,
    String? createdAt,
    String? lastFollowUp,
    String? notes,
    String? expectedDelivery,
    double? saleAmount,
  }) {
    return Enquiry(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      bikeModel: bikeModel ?? this.bikeModel,
      bikeCategory: bikeCategory ?? this.bikeCategory,
      enquiryType: enquiryType ?? this.enquiryType,
      status: status ?? this.status,
      source: source ?? this.source,
      budget: budget ?? this.budget,
      createdAt: createdAt ?? this.createdAt,
      lastFollowUp: lastFollowUp ?? this.lastFollowUp,
      notes: notes ?? this.notes,
      expectedDelivery: expectedDelivery ?? this.expectedDelivery,
      saleAmount: saleAmount ?? this.saleAmount,
    );
  }
}

enum ContactMethod {
  phone('Phone'),
  email('Email'),
  whatsapp('WhatsApp'),
  inPerson('In-Person');

  const ContactMethod(this.label);
  final String label;
}

enum FollowUpOutcome {
  interested('Interested'),
  notInterested('Not Interested'),
  needsTime('Needs Time'),
  priceNegotiation('Price Negotiation'),
  converted('Converted');

  const FollowUpOutcome(this.label);
  final String label;
}

class FollowUp {
  final String id;
  final String enquiryId;
  final String date;
  final String notes;
  final String? nextFollowUpDate;
  final ContactMethod contactMethod;
  final FollowUpOutcome outcome;

  FollowUp({
    required this.id,
    required this.enquiryId,
    required this.date,
    required this.notes,
    this.nextFollowUpDate,
    required this.contactMethod,
    required this.outcome,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'enquiryId': enquiryId,
      'date': date,
      'notes': notes,
      'nextFollowUpDate': nextFollowUpDate,
      'contactMethod': contactMethod.name,
      'outcome': outcome.name,
    };
  }

  factory FollowUp.fromJson(Map<String, dynamic> json) {
    return FollowUp(
      id: json['id'] as String,
      enquiryId: json['enquiryId'] as String,
      date: json['date'] as String,
      notes: json['notes'] as String,
      nextFollowUpDate: json['nextFollowUpDate'] as String?,
      contactMethod: ContactMethod.values.firstWhere(
        (e) => e.name == json['contactMethod'],
        orElse: () => ContactMethod.phone,
      ),
      outcome: FollowUpOutcome.values.firstWhere(
        (e) => e.name == json['outcome'],
        orElse: () => FollowUpOutcome.interested,
      ),
    );
  }
}

class DashboardStats {
  final int totalEnquiries;
  final int underProcess;
  final int closed;
  final int sold;
  final double conversionRate;
  final int digitalEnquiries;
  final int normalEnquiries;
  final double monthlyRevenue;

  DashboardStats({
    required this.totalEnquiries,
    required this.underProcess,
    required this.closed,
    required this.sold,
    required this.conversionRate,
    required this.digitalEnquiries,
    required this.normalEnquiries,
    required this.monthlyRevenue,
  });
}

