class OpportunityModel {
  final String id;
  final String title;
  final String company;
  final String location;
  final String description;
  final String category;
  final String duration;
  final String? compensation;
  final List<String> skills;
  final String postedBy;
  final String postedByName;
  final DateTime createdAt;
  final bool isVerified;

  OpportunityModel({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.description,
    required this.category,
    required this.duration,
    required this.compensation,
    required this.skills,
    required this.postedBy,
    required this.postedByName,
    required this.createdAt,
    required this.isVerified,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'company': company,
      'location': location,
      'description': description,
      'category': category,
      'duration': duration,
      'compensation': compensation,
      'skills': skills,
      'postedBy': postedBy,
      'postedByName': postedByName,
      'createdAt': createdAt.toIso8601String(),
      'isVerified': isVerified,
    };
  }

  factory OpportunityModel.fromMap(String id, Map<String, dynamic> map) {
    return OpportunityModel(
      id: id,
      title: map['title'] ?? '',
      company: map['company'] ?? '',
      location: map['location'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? 'General',
      duration: map['duration'] ?? 'Flexible',
      compensation: map['compensation'],
      skills: List<String>.from(map['skills'] ?? []),
      postedBy: map['postedBy'] ?? '',
      postedByName: map['postedByName'] ?? '',
      createdAt:
          DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      isVerified: map['isVerified'] ?? false,
    );
  }
}
