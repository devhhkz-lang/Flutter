import 'package:flutter/material.dart';
class CityFilter extends StatelessWidget {const CityFilter({super.key, required this.city,required this.choices, required this.onChanged});final String? city;final List<String> choices;final ValueChanged<String?> onChanged;
@override Widget build(BuildContext context) => DropdownButtonFormField<String>(
            decoration: const InputDecoration(labelText: 'City'),
            initialValue: city ?? '',
            items: [
              const DropdownMenuItem(value: '', child: Text('All cities')),
              for (final city in choices)
                DropdownMenuItem(value: city, child: Text(city)),
            ],
            onChanged: (city) {
              onChanged(city == '' ? null : city);
            },
          );
}
