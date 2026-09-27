import 'package:flutter/material.dart';

const bool useDemoInquiries = true;

enum MockInquiryStatus { pending, confirmed, unavailable }

class MockInquiry {
  final String id;
  final String customerName;
  final String initials;
  final String productName;
  final String price;
  final MockInquiryStatus status;
  final String date;
  final Color avatarColor;
  final String imageUrl;

  const MockInquiry({
    required this.id,
    required this.customerName,
    required this.initials,
    required this.productName,
    required this.price,
    required this.status,
    required this.date,
    required this.avatarColor,
    this.imageUrl = '',
  });
}

final List<MockInquiry> sharedMockInquiries = [
  const MockInquiry(
    id: '12345',
    customerName: 'Lain Iwakura',
    initials: 'L',
    productName: 'NAVI Processor Board & Cable',
    price: '₹899',
    status: MockInquiryStatus.pending,
    date: '10m ago',
    avatarColor: Color(0xFFFFD1D1),
  ),
  const MockInquiry(
    id: '12344',
    customerName: 'Kaiji Itou',
    initials: 'K',
    productName: 'Magnetic Dice & Tile Cup Set',
    price: '₹1,299',
    status: MockInquiryStatus.confirmed,
    date: '1h ago',
    avatarColor: Color(0xFFC7B9FF),
  ),
  const MockInquiry(
    id: '12343',
    customerName: 'Avilio Bruno',
    initials: 'A',
    productName: 'Vintage Wool Overcoat (Charcoal)',
    price: '₹2,499',
    status: MockInquiryStatus.unavailable,
    date: '2h ago',
    avatarColor: Color(0xFFB5E3F0),
  ),
  const MockInquiry(
    id: '12342',
    customerName: 'Spike Spiegel',
    initials: 'S',
    productName: 'Jericho 941 R Custom Grips',
    price: '₹4,500',
    status: MockInquiryStatus.pending,
    date: '3h ago',
    avatarColor: Color(0xFFFDE68A),
  ),
  const MockInquiry(
    id: '12341',
    customerName: 'Motoko Kusanagi',
    initials: 'M',
    productName: 'Optical Camouflage Jacket',
    price: '₹12,000',
    status: MockInquiryStatus.confirmed,
    date: '5h ago',
    avatarColor: Color(0xFFA7F3D0),
  ),
  const MockInquiry(
    id: '12340',
    customerName: 'Shinji Ikari',
    initials: 'S',
    productName: 'SDAT Cassette Player',
    price: '₹3,200',
    status: MockInquiryStatus.pending,
    date: '1d ago',
    avatarColor: Color(0xFFE9D5FF),
  ),
  const MockInquiry(
    id: '12339',
    customerName: 'Faye Valentine',
    initials: 'F',
    productName: 'Red Sunglasses',
    price: '₹1,500',
    status: MockInquiryStatus.unavailable,
    date: '1d ago',
    avatarColor: Color(0xFFFECACA),
  ),
  const MockInquiry(
    id: '12338',
    customerName: 'Guts',
    initials: 'G',
    productName: 'Dragon Slayer Prop Replica',
    price: '₹25,000',
    status: MockInquiryStatus.confirmed,
    date: '2d ago',
    avatarColor: Color(0xFFD1D5DB),
  ),
  const MockInquiry(
    id: '12337',
    customerName: 'Revy',
    initials: 'R',
    productName: 'Sword Cutlass Dual Holster',
    price: '₹8,500',
    status: MockInquiryStatus.pending,
    date: '2d ago',
    avatarColor: Color(0xFFFCA5A5),
  ),
  const MockInquiry(
    id: '12336',
    customerName: 'Edward Elric',
    initials: 'E',
    productName: 'Automail Maintenance Kit',
    price: '₹5,600',
    status: MockInquiryStatus.confirmed,
    date: '3d ago',
    avatarColor: Color(0xFFFCD34D),
  ),
];
