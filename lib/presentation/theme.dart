import 'package:material_ui/material_ui.dart';

const pine = Color(0xff163d31),
    cream = Color(0xfffaf8f0),
    mint = Color(0xffdfeadc),
    orange = Color(0xffbd4124);
TextStyle heading(double n, [Color color = pine]) => TextStyle(
  fontWeight: FontWeight.w800,
  fontSize: n,
  letterSpacing: -n * .035,
  height: 1.08,
  color: color,
);
const label = TextStyle(
  fontSize: 11,
  letterSpacing: 1.4,
  fontWeight: FontWeight.w800,
);
const gap = SizedBox(height: 16);
Widget photo(int id) => Image.asset('assets/dishes/$id.jpg', fit: BoxFit.cover);
Widget pillIcon(IconData icon, String name, VoidCallback action) =>
    IconButton.filled(
      onPressed: action,
      tooltip: name,
      style: IconButton.styleFrom(
        backgroundColor: cream,
        foregroundColor: orange,
      ),
      icon: Icon(icon, size: 21),
    );
