import 'package:flutter/material.dart';

class ColorPicker extends StatelessWidget {
  final String selectedColor;
  final Function(String) onColorSelected;
  final List<Color> colors;

  const ColorPicker({
    Key? key,
    required this.selectedColor,
    required this.onColorSelected,
    this.colors = const [
      Colors.white,
      Colors.amber,
      Colors.lightGreen,
      Colors.lightBlue,
      Colors.pink,
      Colors.purple,
      Colors.orange,
      Colors.red,
      Colors.teal,
      Colors.cyan,
    ],
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose Color',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ),
        SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: colors.map((color) {
            final colorHex = '#${color.value.toRadixString(16).substring(2, 8)}';
            final isSelected = selectedColor == colorHex;
            
            return GestureDetector(
              onTap: () => onColorSelected(colorHex),
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Colors.deepPurple : Colors.grey,
                    width: isSelected ? 4 : 2,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.deepPurple.withOpacity(0.5),
                            blurRadius: 8,
                            spreadRadius: 2,
                          )
                        ]
                      : [],
                ),
                child: isSelected
                    ? Center(
                        child: Icon(
                          Icons.check,
                          color: Colors.deepPurple,
                          size: 24,
                        ),
                      )
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}