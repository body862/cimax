class UserModel {
  final String uid;
  final String? name;
  final String? email;
  final String? photoUrl;
  final DateTime? createdAt;
  final List<int> watchlistMovies;
  final List<int> watchlistSeries;
  const UserModel({
    required this.uid,
    this.name,
    this.email,
    this.photoUrl,
    this.createdAt,
    this.watchlistMovies = const [],
    this.watchlistSeries = const [],
  });
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] ?? '',
      name: json['name'],
      email: json['email'],
      photoUrl: json['photoUrl'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      watchlistMovies: List<int>.from(json['watchlistMovies'] ?? []),
      watchlistSeries: List<int>.from(json['watchlistSeries'] ?? []),
    );
  }
  Map<String, dynamic> toJson() => {
    'uid': uid,
    'name': name,
    'email': email,
    'photoUrl': photoUrl,
    'createdAt': createdAt?.toIso8601String(),
    'watchlistMovies': watchlistMovies,
    'watchlistSeries': watchlistSeries,
  };
  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? photoUrl,
    DateTime? createdAt,
    List<int>? watchlistMovies,
    List<int>? watchlistSeries,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      watchlistMovies: watchlistMovies ?? this.watchlistMovies,
      watchlistSeries: watchlistSeries ?? this.watchlistSeries,
    );
  }
}