import 'package:flutter/material.dart';

class Club {
  final String id;
  final String name;
  final String shortName;
  final String description;
  final String category;
  final String logoAsset;
  final String coverAsset;
  final String email;
  final String phone;
  final String instagramUrl;
  final String colorHex;

  const Club({
    required this.id,
    required this.name,
    required this.shortName,
    required this.description,
    required this.category,
    required this.logoAsset,
    required this.coverAsset,
    required this.email,
    required this.phone,
    required this.instagramUrl,
    required this.colorHex,
  });

  Color get color => Color(int.parse(colorHex.replaceFirst('#', 'FF'), radix: 16));

  factory Club.fromJson(Map<String, dynamic> json) => Club(
        id: json['id'] as String,
        name: json['name'] as String,
        shortName: json['shortName'] as String,
        description: json['description'] as String,
        category: json['category'] as String,
        logoAsset: json['logoAsset'] as String,
        coverAsset: json['coverAsset'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String,
        instagramUrl: json['instagramUrl'] as String,
        colorHex: json['colorHex'] as String,
      );
}
