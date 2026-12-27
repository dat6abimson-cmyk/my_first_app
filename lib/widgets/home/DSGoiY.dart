import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DanhSachGoiY extends StatelessWidget {
  const DanhSachGoiY({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gợi ý hàng đầu cho bạn',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('foods')
                .where('is_available', isEqualTo: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (snapshot.hasError) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text('Không tải được thực đơn: ${snapshot.error}'),
                );
              }

              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Chưa có món ăn nào đang mở bán.'),
                );
              }

              return Column(
                children: docs.map((doc) {
                  final data = doc.data();
                  final name = data['name']?.toString() ?? 'Không tên';
                  final price = data['price'] ?? 0;
                  final category = data['category']?.toString() ?? '';
                  final imageUrl = data['image_url']?.toString() ?? '';
                  final detail = category.isNotEmpty
                      ? '$category  ·  $price đ'
                      : 'Giá: $price đ';

                  return _RestaurantTile(
                    name: name,
                    detail: detail,
                    image: imageUrl,
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RestaurantTile extends StatelessWidget {
  const _RestaurantTile({
    required this.name,
    required this.detail,
    required this.image,
  });
  final String name;
  final String detail;
  final String image;

  @override
  Widget build(BuildContext context) {
    final laLinkAnh =
        image.startsWith('http://') || image.startsWith('https://');

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 70,
              height: 70,
              child: laLinkAnh
                  ? Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ColoredBox(
                        color: Color(0xFFFFF3E0),
                        child: Icon(Icons.fastfood, color: Colors.orange),
                      ),
                    )
                  : const ColoredBox(
                      color: Color(0xFFFFF3E0),
                      child: Icon(Icons.fastfood, color: Colors.orange),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 6),
                const Row(
                  children: [
                    Icon(
                      Icons.star_rounded,
                      color: Color(0xFFFFA000),
                      size: 16,
                    ),
                    SizedBox(width: 3),
                    Text('4.8  ·  1.2 km', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Colors.grey),
        ],
      ),
    );
  }
}
