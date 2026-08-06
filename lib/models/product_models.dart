import 'package:flutter/material.dart';

class CollectionModel {
  final String title;
  final String description;
  final String badge;
  final Color badgeColor;

  CollectionModel({
    required this.title,
    required this.description,
    required this.badge,
    required this.badgeColor,
  });
}

class MarketRateModel {
  final String purityName;
  final String description;
  final double ratePerGram;
  final double changeAmount;
  final double changePercentage;
  final bool isUp;

  MarketRateModel({
    required this.purityName,
    required this.description,
    required this.ratePerGram,
    required this.changeAmount,
    required this.changePercentage,
    required this.isUp,
  });
}

class ProductModel {
  final String id;
  final String name;
  final String metal;
  final String purity;
  final String weight;
  final String price;
  final double rating;
  final String imageUrl;

  ProductModel({
    required this.id,
    required this.name,
    required this.metal,
    required this.purity,
    required this.weight,
    required this.price,
    required this.rating,
    required this.imageUrl,
  });
}

class SearchProductModel {
  final String id;
  final String name;
  final String collection;
  final String metal;
  final String category;
  final String purity;
  final double price;
  final double rating;

  SearchProductModel({
    required this.id,
    required this.name,
    required this.collection,
    required this.metal,
    required this.category,
    required this.purity,
    required this.price,
    required this.rating,
  });
}

class PremiumProductModel {
  final String id;
  final String name;
  final String metal;
  final String purity;
  final String weight;
  final String makingCharges;
  final String price;
  final bool isAvailable;
  final double rating;

  PremiumProductModel({
    required this.id,
    required this.name,
    required this.metal,
    required this.purity,
    required this.weight,
    required this.makingCharges,
    required this.price,
    required this.isAvailable,
    required this.rating,
  });
}
