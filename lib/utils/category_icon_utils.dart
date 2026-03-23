import 'package:flutter/material.dart';

class CategoryIconUtils {
  static IconData getIconData(String iconName) {
    switch (iconName) {
      case 'restaurant': return Icons.restaurant;
      case 'fastfood': return Icons.fastfood;
      case 'local_cafe': return Icons.local_cafe;
      case 'local_bar': return Icons.local_bar;
      case 'local_pizza': return Icons.local_pizza;
      case 'cake': return Icons.cake;
      case 'icecream': return Icons.icecream;
      case 'bubble_chart': return Icons.bubble_chart;
      
      case 'shopping_cart': return Icons.shopping_cart;
      case 'shopping_bag': return Icons.shopping_bag;
      case 'storefront': return Icons.storefront;
      case 'checkroom': return Icons.checkroom;
      case 'card_giftcard': return Icons.card_giftcard;
      case 'watch': return Icons.watch;
      case 'phone_android': return Icons.phone_android;
      case 'laptop_mac': return Icons.laptop_mac;
      case 'headphones': return Icons.headphones;
      
      case 'directions_bus': return Icons.directions_bus;
      case 'directions_car': return Icons.directions_car;
      case 'flight': return Icons.flight;
      case 'train': return Icons.train;
      case 'pedal_bike': return Icons.pedal_bike;
      case 'two_wheeler': return Icons.two_wheeler;
      case 'local_gas_station': return Icons.local_gas_station;
      
      case 'tv': return Icons.tv;
      case 'movie': return Icons.movie;
      case 'sports_esports': return Icons.sports_esports;
      case 'music_note': return Icons.music_note;
      case 'brush': return Icons.brush;
      case 'palette': return Icons.palette;
      case 'sports_soccer': return Icons.sports_soccer;
      case 'festival': return Icons.festival;
      
      case 'home': return Icons.home_outlined;
      case 'chair': return Icons.chair;
      case 'medical_services': return Icons.medical_services;
      case 'local_hospital': return Icons.local_hospital;
      case 'school': return Icons.school;
      case 'child_care': return Icons.child_care;
      case 'pets': return Icons.pets;
      case 'fitness_center': return Icons.fitness_center;
      case 'spa': return Icons.spa;
      
      case 'account_balance': return Icons.account_balance;
      case 'account_balance_wallet': return Icons.account_balance_wallet;
      case 'savings': return Icons.savings;
      case 'payments': return Icons.payments;
      case 'credit_card': return Icons.credit_card;
      case 'request_quote': return Icons.request_quote;
      case 'trending_up': return Icons.trending_up;
      case 'trending_down': return Icons.trending_down;
      case 'receipt_long': return Icons.receipt_long;
      
      case 'today': return Icons.today;
      case 'star': return Icons.star;
      case 'favorite': return Icons.favorite;
      case 'work': return Icons.work;
      case 'menu_book': return Icons.menu_book;
      case 'eco': return Icons.eco;
      case 'auto_awesome': return Icons.auto_awesome;
      default: return Icons.category;
    }
  }

  static Color getIconColor(String iconName) {
    switch (iconName) {
      case 'restaurant': return Colors.orange;
      case 'fastfood': return Colors.deepOrange;
      case 'local_cafe': return Colors.brown;
      case 'local_bar': return Colors.purpleAccent;
      case 'local_pizza': return Colors.redAccent;
      case 'cake': return Colors.pinkAccent;
      case 'icecream': return Colors.lightBlueAccent;
      case 'bubble_chart': return Colors.tealAccent.shade700;
      
      case 'shopping_cart': return Colors.teal;
      case 'shopping_bag': return Colors.green;
      case 'storefront': return Colors.blueGrey;
      case 'checkroom': return Colors.pink;
      case 'card_giftcard': return Colors.redAccent;
      case 'watch': return Colors.blueGrey;
      case 'phone_android': return Colors.indigo;
      case 'laptop_mac': return Colors.cyan;
      case 'headphones': return Colors.deepPurpleAccent;
      
      case 'directions_bus': return Colors.teal;
      case 'directions_car': return Colors.blue;
      case 'flight': return Colors.lightBlue;
      case 'train': return Colors.indigoAccent;
      case 'pedal_bike': return Colors.green;
      case 'two_wheeler': return Colors.deepOrange;
      case 'local_gas_station': return Colors.orangeAccent;
      
      case 'tv': return Colors.purple;
      case 'movie': return Colors.deepPurple;
      case 'sports_esports': return Colors.indigoAccent;
      case 'music_note': return Colors.pinkAccent;
      case 'brush': return Colors.amber;
      case 'palette': return Colors.deepOrange;
      case 'sports_soccer': return Colors.lightGreen;
      case 'festival': return Colors.orange;
      
      case 'home': return Colors.indigo;
      case 'chair': return Colors.brown;
      case 'medical_services': return Colors.red;
      case 'local_hospital': return Colors.redAccent;
      case 'school': return Colors.green;
      case 'child_care': return Colors.lightBlue;
      case 'pets': return Colors.deepOrange;
      case 'fitness_center': return Colors.teal;
      case 'spa': return Colors.tealAccent.shade700;
      
      case 'account_balance': return Colors.blueAccent;
      case 'account_balance_wallet': return Colors.amber.shade700;
      case 'savings': return Colors.pinkAccent;
      case 'payments': return Colors.green;
      case 'credit_card': return Colors.deepPurple;
      case 'request_quote': return Colors.teal;
      case 'trending_up': return Colors.greenAccent.shade700;
      case 'trending_down': return Colors.redAccent;
      case 'receipt_long': return Colors.blueGrey;
      
      case 'today': return Colors.blue;
      case 'star': return Colors.amber;
      case 'favorite': return Colors.pink;
      case 'work': return Colors.brown;
      case 'menu_book': return Colors.lightGreen;
      case 'eco': return Colors.green;
      case 'auto_awesome': return Colors.purpleAccent;
      default: return Colors.grey;
    }
  }
}
