import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      padding: const EdgeInsets.all(20),
      crossAxisCount: 2,
      crossAxisSpacing: 20,
      mainAxisSpacing: 20,
      children: [
        _ServiceCard(
          title: 'Calling Plans',
          icon: Iconsax.call_calling,
          color: const Color.fromARGB(255, 228, 17, 17),
          onTap: () {},
        ),
        _ServiceCard(
          title: 'Top-Up',
          icon: Iconsax.mobile,
          color: const Color.fromARGB(255, 4, 84, 91),
          onTap: () {
            Navigator.pushNamed(context, '/topup');
          },
        ),
        _ServiceCard(
          title: 'History',
          icon: Iconsax.clock,
          color: Colors.orange,
          onTap: () {},
        ),
        _ServiceCard(
          title: 'Promotions',
          icon: Iconsax.discount_shape,
          color: const Color.fromARGB(255, 65, 8, 75),
          onTap: () {},
        ),
      ],
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ServiceCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.2), color.withOpacity(0.05)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 15),
              Text(
                title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
