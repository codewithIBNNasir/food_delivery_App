import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dinedrop/models/address.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.addresses,
    this.photoUrl = '',
    this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String photoUrl;
  final DateTime? createdAt;
  final List<Address> addresses;

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? photoUrl,
    DateTime? createdAt,
    List<Address>? addresses,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      addresses: addresses ?? this.addresses,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'photoUrl': photoUrl,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
      'addresses': addresses
          .map(
            (address) => {
              'id': address.id,
              'label': address.label,
              'line1': address.line1,
              'city': address.city,
              'latitude': address.latitude,
              'longitude': address.longitude,
            },
          )
          .toList(),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    final addressesData = (map['addresses'] as List<dynamic>? ?? const []);
    return UserProfile(
      id: (map['id'] ?? '') as String,
      name: (map['name'] ?? 'DineDrop User') as String,
      email: (map['email'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
      photoUrl: (map['photoUrl'] ?? '') as String,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      addresses: addressesData
          .map(
            (entry) => Address(
              id: (entry['id'] ?? '') as String,
              label: (entry['label'] ?? 'Address') as String,
              line1: (entry['line1'] ?? '') as String,
              city: (entry['city'] ?? '') as String,
              latitude: (entry['latitude'] as num?)?.toDouble() ?? 0,
              longitude: (entry['longitude'] as num?)?.toDouble() ?? 0,
            ),
          )
          .toList(),
    );
  }
}
