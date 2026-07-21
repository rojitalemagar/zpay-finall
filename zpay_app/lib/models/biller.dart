import 'package:flutter/material.dart';

class Biller {
  const Biller({required this.id, required this.name, required this.category, required this.icon});

  factory Biller.fromJson(Map<String, dynamic> json) {
    return Biller(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      icon: json['icon'] as String,
    );
  }

  final String id;
  final String name;
  final String category;
  final String icon;

  IconData get iconData => switch (icon) {
    'bolt' => Icons.bolt_rounded,
    'router' => Icons.router_rounded,
    'water_drop' => Icons.water_drop_rounded,
    'live_tv' => Icons.live_tv_rounded,
    'school' => Icons.school_rounded,
    _ => Icons.receipt_long_rounded,
  };
}

class BillDue {
  const BillDue({required this.biller, required this.customerId, required this.dueAmountNpr, required this.dueDate});

  factory BillDue.fromJson(Map<String, dynamic> json) {
    return BillDue(
      biller: Biller.fromJson(json['biller'] as Map<String, dynamic>),
      customerId: json['customerId'] as String,
      dueAmountNpr: json['dueAmountNpr'] as int,
      dueDate: DateTime.parse(json['dueDate'] as String).toLocal(),
    );
  }

  final Biller biller;
  final String customerId;
  final int dueAmountNpr;
  final DateTime dueDate;
}
