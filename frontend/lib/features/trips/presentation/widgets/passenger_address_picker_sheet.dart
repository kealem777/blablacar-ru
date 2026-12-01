import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class AddressSuggestion {
  final String title;
  final String subtitle;

  const AddressSuggestion({
    required this.title,
    required this.subtitle,
  });
}

/// Reusable Address Picker BottomSheet ("Введите адрес" + "Моё местоположение" + suggestions).
Future<String?> showPassengerAddressPickerSheet(
  BuildContext context, {
  String initialQuery = '',
  List<AddressSuggestion> suggestions = _defaultSuggestions,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x660C0C0C),
    builder: (_) => _PassengerAddressPickerSheet(
      initialQuery: initialQuery,
      suggestions: suggestions,
    ),
  );
}

const List<AddressSuggestion> _defaultSuggestions = [
  AddressSuggestion(
    title: 'Московский, 56',
    subtitle: 'Москва',
  ),
  AddressSuggestion(
    title: 'Улица Солнечная, дом 1',
    subtitle: 'Москва, Московская область',
  ),
  AddressSuggestion(
    title: 'Улица Ленина, дом 5',
    subtitle: 'Москва, Московская область',
  ),
  AddressSuggestion(
    title: 'Улица Пушкина, дом 10',
    subtitle: 'Москва, Московская область',
  ),
  AddressSuggestion(
    title: 'Улица Лунная, дом 2',
    subtitle: 'Москва, Московская область',
  ),
  AddressSuggestion(
    title: 'Проспект Мечты, дом 12',
    subtitle: 'Москва, Московская область',
  ),
];

class _PassengerAddressPickerSheet extends StatefulWidget {
  final String initialQuery;
  final List<AddressSuggestion> suggestions;

  const _PassengerAddressPickerSheet({
    required this.initialQuery,
    required this.suggestions,
  });

  @override
  State<_PassengerAddressPickerSheet> createState() =>
      _PassengerAddressPickerSheetState();
}

class _PassengerAddressPickerSheetState
    extends State<_PassengerAddressPickerSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery)
      ..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<AddressSuggestion> get _filtered {
    final q = _controller.text.trim().toLowerCase();
    if (q.isEmpty) return widget.suggestions;
    return widget.suggestions
        .where(
          (s) =>
              s.title.toLowerCase().contains(q) ||
              s.subtitle.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final items = _filtered;

    return Container(
      height: screenHeight * 0.92,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 24,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 43,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0xFFCACBCE),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 10),

          // Search Box with green border & green pin
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: const Color(0xFF1EB74D),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.location_on_rounded,
                    color: Color(0xFF1EB74D),
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      cursorColor: const Color(0xFF0C0C0C),
                      textInputAction: TextInputAction.done,
                      onSubmitted: (value) {
                        final trimmed = value.trim();
                        if (trimmed.isNotEmpty) {
                          Navigator.of(context).pop(trimmed);
                        }
                      },
                      style: const TextStyle(
                        color: Color(0xFF0C0C0C),
                        fontSize: 16,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w400,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Введите адрес',
                        hintStyle: TextStyle(
                          color: Color(0x7F0C0C0C),
                          fontSize: 16,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w400,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  if (_controller.text.isNotEmpty)
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: Color(0xFF95969C),
                      ),
                      onPressed: _controller.clear,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Suggestions List
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              children: [
                // "Моё местоположение"
                InkWell(
                  onTap: () async {
                    try {
                      var perm = await Geolocator.checkPermission();
                      if (perm == LocationPermission.denied) {
                        perm = await Geolocator.requestPermission();
                      }
                      if (perm == LocationPermission.whileInUse ||
                          perm == LocationPermission.always) {
                        await Geolocator.getCurrentPosition(
                          locationSettings: const LocationSettings(
                            accuracy: LocationAccuracy.low,
                            timeLimit: Duration(seconds: 5),
                          ),
                        );
                      }
                    } catch (_) {}
                    if (context.mounted) {
                      Navigator.of(context).pop('Моё местоположение');
                    }
                  },
                  child: const SizedBox(
                    height: 56,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            color: Color(0xFF83848A),
                            size: 24,
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              'Моё местоположение',
                              style: TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 16,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w600,
                                height: 1.50,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Suggested addresses
                ...items.map(
                  (item) => InkWell(
                    onTap: () => Navigator.of(context).pop(item.title),
                    child: Container(
                      height: 64,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: Color(0xFF83848A),
                            size: 24,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF0C0C0C),
                                    fontSize: 16,
                                    fontFamily: 'Gilroy',
                                    fontWeight: FontWeight.w600,
                                    height: 1.35,
                                  ),
                                ),
                                Text(
                                  item.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF61636B),
                                    fontSize: 14,
                                    fontFamily: 'Gilroy',
                                    fontWeight: FontWeight.w400,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}
