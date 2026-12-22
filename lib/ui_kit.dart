import 'package:material_ui/material_ui.dart';

class C {
  static const cream = Color(0xFFFFF8EC);
  static const lavender = Color(0xFFB9A7E6);
  static const deep = Color(0xFF6F5AA8);
  static const ink = Color(0xFF352A4D);
  static const blue = Color(0xFFBFDCEB);
  static const mint = Color(0xFFBFE3CF);
  static const peach = Color(0xFFF6C9A8);
  static const card = Color(0xFFFFFEFA);
}

class PageTitle extends StatelessWidget {
  const PageTitle({super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          color: C.ink,
        ),
      ),
      const SizedBox(height: 4),
      Text(subtitle, style: const TextStyle(color: C.deep, height: 1.35)),
    ],
  );
}

class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
  });
  final IconData icon;
  final String title;
  final String text;
  @override
  Widget build(BuildContext context) => DawnCard(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          backgroundColor: C.lavender.withValues(alpha: .35),
          child: Icon(icon, color: C.deep),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: C.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(text, style: const TextStyle(color: C.deep, height: 1.35)),
            ],
          ),
        ),
      ],
    ),
  );
}

class DawnCard extends StatelessWidget {
  const DawnCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: C.card.withValues(alpha: .94),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: C.lavender.withValues(alpha: .35)),
      boxShadow: [
        BoxShadow(
          color: C.deep.withValues(alpha: .08),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: child,
  );
}

class Pill extends StatelessWidget {
  const Pill({super.key, required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: C.peach.withValues(alpha: .55),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: C.ink),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: C.ink,
          ),
        ),
      ],
    ),
  );
}

class Progress extends StatelessWidget {
  const Progress({super.key, required this.value});
  final double value;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(99),
    child: LinearProgressIndicator(
      minHeight: 12,
      value: value,
      backgroundColor: const Color(0xFFE9E1FA),
      color: C.deep,
    ),
  );
}
