import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CitySelectionScreen extends StatefulWidget {
  final Function(String city)? onCitySelected;

  const CitySelectionScreen({super.key, this.onCitySelected});

  @override
  State<CitySelectionScreen> createState() => _CitySelectionScreenState();
}

class _CitySelectionScreenState extends State<CitySelectionScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  static const Map<String, List<String>> _allCities = {
    'А': ['Абакан', 'Анадырь', 'Архангельск', 'Астрахань'],
    'Б': ['Барнаул', 'Белгород', 'Биробиджан', 'Благовещенск', 'Брянск'],
    'В': [
      'Владивосток',
      'Владикавказ',
      'Владимир',
      'Волгоград',
      'Вологда',
      'Воронеж'
    ],
    'Г': ['Гатчина', 'Горно-Алтайск', 'Грозный'],
    'Е': ['Екатеринбург', 'Ессентуки'],
    'И': ['Иваново', 'Ижевск', 'Иркутск'],
    'К': [
      'Казань',
      'Калининград',
      'Калуга',
      'Кемерово',
      'Киров',
      'Кострома',
      'Краснодар',
      'Красноярск',
      'Курган',
      'Курск'
    ],
    'Л': ['Липецк'],
    'М': ['Магадан', 'Майкоп', 'Махачкала', 'Москва', 'Мурманск'],
    'Н': [
      'Нальчик',
      'Нарьян-Мар',
      'Нижний Новгород',
      'Новосибирск',
      'Новый Уренгой'
    ],
    'О': ['Омск', 'Орел', 'Оренбург'],
    'П': ['Пенза', 'Пермь', 'Петрозаводск', 'Петропавловск-Камчатский', 'Псков'],
    'Р': ['Ростов-на-Дону', 'Рязань'],
    'С': [
      'Салехард',
      'Самара',
      'Санкт-Петербург',
      'Саранск',
      'Саратов',
      'Севастополь',
      'Симферополь',
      'Смоленск',
      'Сочи',
      'Ставрополь',
      'Сургут',
      'Сыктывкар'
    ],
    'Т': ['Тамбов', 'Тверь', 'Томск', 'Тула', 'Тюмень'],
    'У': ['Улан-Удэ', 'Ульяновск', 'Уфа'],
    'Х': ['Хабаровск', 'Ханты-Мансийск'],
    'Ч': ['Чебоксары', 'Челябинск', 'Чита'],
    'Э': ['Элиста'],
    'Ю': ['Южно-Сахалинск'],
    'Я': ['Якутск', 'Ярославль'],
  };

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Map<String, List<String>> get _filteredCities {
    if (_searchQuery.trim().isEmpty) {
      return _allCities;
    }
    final query = _searchQuery.trim().toLowerCase();
    final Map<String, List<String>> result = {};
    for (final entry in _allCities.entries) {
      final matched = entry.value
          .where((city) => city.toLowerCase().contains(query))
          .toList();
      if (matched.isNotEmpty) {
        result[entry.key] = matched;
      }
    }
    return result;
  }

  void _selectCity(String city) {
    if (widget.onCitySelected != null) {
      widget.onCitySelected!(city);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Выбран город: $city'),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredCities;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.white,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header matching Figma: "Выберите ваш город"
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 8, bottom: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Color(0xFFE4E5E6),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20,
                        color: Color(0xFF0C0C0C),
                      ),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Выберите ваш город',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48), // Balances the back icon
                  ],
                ),
              ),

              // Search & Subtitle area
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subtitle from Figma
                    const Text(
                      'Поездки доступны в выбранном городе и его окрестностях',
                      style: TextStyle(
                        color: Color(0x7F0C0C0C),
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        height: 1.33,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Search input matching Figma border & search icon
                    Container(
                      height: 44,
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Color(0xFFE4E5E6),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.search_rounded,
                            size: 22,
                            color: Color(0x7F0C0C0C),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (val) {
                                setState(() {
                                  _searchQuery = val;
                                });
                              },
                              style: const TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Поиск города...',
                                hintStyle: TextStyle(
                                  color: Color(0x7F0C0C0C),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          if (_searchQuery.isNotEmpty)
                            IconButton(
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: Color(0x7F0C0C0C),
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // City List
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_city_rounded,
                              size: 48,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Город не найден',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final letter = filtered.keys.elementAt(index);
                          final cities = filtered[letter]!;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: Color(0xFFE4E5E6),
                                  width: 1,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Alphabet Badge: "А", "Б", etc. (#F3F3F3 pill)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3F3F3),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    letter,
                                    style: const TextStyle(
                                      color: Color(0xFF0C0C0C),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      height: 1.38,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Cities in group
                                ...cities.map(
                                  (city) => InkWell(
                                    onTap: () => _selectCity(city),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: Text(
                                          city,
                                          style: const TextStyle(
                                            color: Color(0xFF0C0C0C),
                                            fontSize: 17,
                                            fontWeight: FontWeight.w400,
                                            height: 1.29,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
