import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/models/geo_place.dart';
import '../../../../core/providers/app_providers.dart';

/// Открывает шторку выбора реального адреса/города через геокодер (Mapbox / OSM).
/// Пользователь может выбрать только подтверждённый географический объект с `place_id` и координатами.
Future<GeoPlace?> showPlacePickerSheet(
  BuildContext context, {
  String initialQuery = '',
  String hintText = 'Введите город или адрес',
}) {
  return showModalBottomSheet<GeoPlace>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x660C0C0C),
    builder: (_) => _PlacePickerSheet(
      initialQuery: initialQuery,
      hintText: hintText,
    ),
  );
}

/// Обратная совместимость для строковых вызовов.
Future<String?> showPassengerAddressPickerSheet(
  BuildContext context, {
  String initialQuery = '',
}) async {
  final place = await showPlacePickerSheet(
    context,
    initialQuery: initialQuery,
  );
  return place?.displayLabel;
}

class _PlacePickerSheet extends ConsumerStatefulWidget {
  final String initialQuery;
  final String hintText;

  const _PlacePickerSheet({
    required this.initialQuery,
    required this.hintText,
  });

  @override
  ConsumerState<_PlacePickerSheet> createState() => _PlacePickerSheetState();
}

class _PlacePickerSheetState extends ConsumerState<_PlacePickerSheet> {
  late final TextEditingController _controller;
  Timer? _debounce;
  List<GeoPlace> _results = const [];
  bool _isLoading = false;
  bool _isResolvingGps = false;
  String? _errorText;
  String _lastSearchedQuery = '';

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    _controller.addListener(_onQueryChanged);
    if (widget.initialQuery.trim().length >= 2) {
      _search(widget.initialQuery.trim());
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged() {
    setState(() {});
    _debounce?.cancel();
    final q = _controller.text.trim();
    if (q.length < 2) {
      setState(() {
        _results = const [];
        _isLoading = false;
        _errorText = null;
        _lastSearchedQuery = '';
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _search(q);
    });
  }

  Future<void> _search(String q) async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorText = null;
      _lastSearchedQuery = q;
    });
    try {
      final items = await ref.read(geoRepositoryProvider).suggest(q);
      if (!mounted || _controller.text.trim() != q) return;
      setState(() {
        _results = items;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || _controller.text.trim() != q) return;
      setState(() {
        _results = const [];
        _isLoading = false;
        _errorText = 'Не удалось загрузить подсказки адресов. Проверьте сеть.';
      });
    }
  }

  Future<void> _pickCurrentLocation() async {
    if (_isResolvingGps) return;
    setState(() => _isResolvingGps = true);
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm != LocationPermission.whileInUse &&
          perm != LocationPermission.always) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Нет доступа к геолокации. Выберите адрес из поиска.'),
              backgroundColor: Color(0xFFEB4244),
            ),
          );
        }
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 7),
        ),
      );
      final place = await ref
          .read(geoRepositoryProvider)
          .reverse(pos.latitude, pos.longitude);
      if (!mounted) return;
      if (place != null) {
        Navigator.of(context).pop(place);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Не удалось определить адрес по GPS. Введите вручную.'),
            backgroundColor: Color(0xFFEB4244),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Геолокация недоступна. Выберите адрес из списка.'),
            backgroundColor: Color(0xFFEB4244),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isResolvingGps = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final q = _controller.text.trim();

    return Container(
      height: screenHeight * 0.90,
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

          // Поле поиска адреса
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
                      textInputAction: TextInputAction.search,
                      onSubmitted: (value) {
                        final trimmed = value.trim();
                        if (trimmed.length >= 2) {
                          _search(trimmed);
                        }
                      },
                      style: const TextStyle(
                        color: Color(0xFF0C0C0C),
                        fontSize: 16,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w400,
                      ),
                      decoration: InputDecoration(
                        hintText: widget.hintText,
                        hintStyle: const TextStyle(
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
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF1EB74D),
                        ),
                      ),
                    )
                  else if (_controller.text.isNotEmpty)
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

          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              children: [
                // "Моё местоположение" через реальный GPS + reverse geocoding
                InkWell(
                  onTap: _isResolvingGps ? null : _pickCurrentLocation,
                  child: SizedBox(
                    height: 56,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          if (_isResolvingGps)
                            const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF1EB74D),
                              ),
                            )
                          else
                            const Icon(
                              Icons.my_location_rounded,
                              color: Color(0xFF1EB74D),
                              size: 22,
                            ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Text(
                              'Моё местоположение',
                              style: TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 16,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE4E5E6)),

                if (q.length < 2)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
                    child: Text(
                      'Начните вводить город, село или адрес (от 2 букв) и выберите вариант из списка.',
                      style: TextStyle(
                        color: Color(0x7F0C0C0C),
                        fontSize: 14,
                        fontFamily: 'Gilroy',
                      ),
                    ),
                  )
                else if (_errorText != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                    child: Text(
                      _errorText!,
                      style: const TextStyle(
                        color: Color(0xFFEB4244),
                        fontSize: 14,
                        fontFamily: 'Gilroy',
                      ),
                    ),
                  )
                else if (!_isLoading &&
                    _lastSearchedQuery.isNotEmpty &&
                    _results.isEmpty)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
                    child: Text(
                      'Адрес не найден. Проверьте написание или укажите ближайший город.',
                      style: TextStyle(
                        color: Color(0xFFEB4244),
                        fontSize: 14,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                else
                  ..._results.map(
                    (place) => Column(
                      children: [
                        InkWell(
                          onTap: () => Navigator.of(context).pop(place),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  color: Color(0xFF83848A),
                                  size: 22,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        place.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Color(0xFF0C0C0C),
                                          fontSize: 15,
                                          fontFamily: 'Gilroy',
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (place.subtitle.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          place.subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0x7F0C0C0C),
                                            fontSize: 13,
                                            fontFamily: 'Gilroy',
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(
                          height: 1,
                          indent: 52,
                          color: Color(0xFFE4E5E6),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
