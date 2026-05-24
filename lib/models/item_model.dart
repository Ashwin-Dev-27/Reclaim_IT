class ItemModel {
  String id;
  String name;
  String type;           // 'Lost' or 'Found'
  String category;
  String location;
  String? liveLocation;  // Automatically captured GPS location
  String description;
  String imagePath;      // Supabase public URL
  DateTime timestamp;
  String postedByEmail;
  String postedByName;   // reporter's full name
  String postedByReg;    // reporter's registration number
  String postedByBranch; // reporter's branch/department
  String status;         // 'open', 'claimed', 'resolved', 'removed'
  String? claimedByEmail;
  String? claimRegNumber;
  String? claimIdCardUrl;
  String? handoverPhotoUrl;

  ItemModel({
    required this.id,
    required this.name,
    required this.type,
    required this.category,
    required this.location,
    this.liveLocation,
    required this.description,
    required this.imagePath,
    required this.timestamp,
    required this.postedByEmail,
    this.postedByName = '',
    this.postedByReg = '',
    this.postedByBranch = '',
    this.status = 'open',
    this.claimedByEmail,
    this.claimRegNumber,
    this.claimIdCardUrl,
    this.handoverPhotoUrl,
  });

  /// Serialize to Supabase snake_case column names
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'category': category,
        'location': location,
        'live_location': liveLocation,
        'description': description,
        'image_path': imagePath,
        'timestamp': timestamp.toIso8601String(),
        'posted_by_email': postedByEmail,
        'posted_by_name': postedByName,
        'posted_by_reg': postedByReg,
        'posted_by_branch': postedByBranch,
        'status': status,
        'claimed_by_email': claimedByEmail,
        'claim_reg_number': claimRegNumber,
        'claim_id_card_url': claimIdCardUrl,
        'handover_photo_url': handoverPhotoUrl,
      };

  /// Supports both new snake_case and legacy camelCase column names
  factory ItemModel.fromJson(Map<String, dynamic> json) => ItemModel(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        type: json['type'] ?? '',
        category: json['category'] ?? '',
        location: json['location'] ?? '',
        liveLocation: json['live_location'],
        description: json['description'] ?? '',
        imagePath: json['image_path'] ?? json['imagePath'] ?? '',
        timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
        postedByEmail: json['posted_by_email'] ?? json['postedByEmail'] ?? '',
        postedByName: json['posted_by_name'] ?? json['postedByName'] ?? '',
        postedByReg: json['posted_by_reg'] ?? json['postedByReg'] ?? '',
        postedByBranch: json['posted_by_branch'] ?? json['postedByBranch'] ?? '',
        status: json['status'] ?? 'open',
        claimedByEmail: json['claimed_by_email'] ?? json['claimedByEmail'],
        claimRegNumber: json['claim_reg_number'] ?? json['claimRegNumber'],
        claimIdCardUrl: json['claim_id_card_url'] ?? json['claimIdCardUrl'],
        handoverPhotoUrl: json['handover_photo_url'] ?? json['handoverPhotoUrl'],
      );
}
