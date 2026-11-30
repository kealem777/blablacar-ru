import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blablacar_ru/features/onboarding/presentation/role_selection_screen.dart';
import 'package:blablacar_ru/features/auth/presentation/phone_auth_screen.dart';

class CitySelectionScreen extends StatefulWidget {
  final UserTripRole? role;
  final Function(String city)? onCitySelected;

  const CitySelectionScreen({
    super.key,
    this.role,
    this.onCitySelected,
  });

  @override
  State<CitySelectionScreen> createState() => _CitySelectionScreenState();
}

class _CitySelectionScreenState extends State<CitySelectionScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';
  String? _selectedCity;
  bool _isSearchFocused = false;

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
    'П': [
      'Пенза',
      'Пермь',
      'Петрозаводск',
      'Петропавловск-Камчатский',
      'Псков'
    ],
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
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      setState(() {
        _isSearchFocused = _searchFocusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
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
    setState(() {
      _selectedCity = city;
    });
  }

  void _onContinue() {
    if (_selectedCity == null) return;

    if (widget.onCitySelected != null) {
      widget.onCitySelected!(_selectedCity!);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PhoneAuthScreen(
            selectedCity: _selectedCity!,
            role: widget.role ?? UserTripRole.passenger,
          ),
        ),
      );
    }
  }

  void _showAddCustomCitySheet() {
    final customCityController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            top: 24,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Укажите ваш город',
                    style: TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 22),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Введите название города или поселка, где вы хотите искать или создавать поездки',
                style: TextStyle(
                  color: Color(0x7F0C0C0C),
                  fontSize: 14,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: customCityController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: 'Например: Минеральные Воды',
                  hintStyle: const TextStyle(
                    color: Color(0x7F0C0C0C),
                    fontSize: 15,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE4E5E6)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF1EB74D), width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1EB74D),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    final entered = customCityController.text.trim();
                    if (entered.isNotEmpty) {
                      Navigator.pop(ctx);
                      _selectCity(entered);
                    }
                  },
                  child: const Text(
                    'Выбрать этот город',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredCities;
    final isSearching = _searchQuery.isNotEmpty || _isSearchFocused;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF1F2F3),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F2F3),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header matching Figma: "Выберите ваш город"
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (Navigator.canPop(context))
                      Positioned(
                        left: 8,
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 20,
                            color: Color(0xFF0C0C0C),
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    const Text(
                      'Выберите ваш город',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF0C0C0C),
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        height: 1.20,
                      ),
                    ),
                  ],
                ),
              ),

              // Search & Subtitle area
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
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

                    // Search input matching Figma: green underline & green icon when active
                    Container(
                      height: 40,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: isSearching
                                ? const Color(0xFF1EB74D)
                                : const Color(0xFFE4E5E6),
                            width: isSearching ? 1.5 : 1.0,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: 22,
                            color: isSearching
                                ? const Color(0xFF1EB74D)
                                : const Color(0x7F0C0C0C),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              focusNode: _searchFocusNode,
                              cursorColor: const Color(0xFF1EB74D),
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
                            GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                              child: Container(
                                width: 18,
                                height: 18,
                                margin: const EdgeInsets.only(right: 4),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF0C0C0C),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // City List Inside Rounded White Container
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                    child: filtered.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.location_off_rounded,
                                    size: 48,
                                    color: Color(0xFF95969C),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Город "$_searchQuery" не найден',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFF0C0C0C),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Нажмите кнопку ниже, чтобы предложить ваш населенный пункт',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Color(0x7F0C0C0C),
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final letter = filtered.keys.elementAt(index);
                              final cities = filtered[letter]!;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Color(0xFFF6F6F7),
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Alphabet Badge: "А", "Б", "М", etc.
                                    Container(
                                      width: 28,
                                      height: 28,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF3F3F3),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        letter,
                                        style: const TextStyle(
                                          color: Color(0xFF0C0C0C),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),

                                    // Cities in group
                                    ...cities.map((city) {
                                      final isSelected = _selectedCity == city;
                                      return InkWell(
                                        onTap: () => _selectCity(city),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 10,
                                            horizontal: 4,
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  city,
                                                  style: TextStyle(
                                                    color: isSelected
                                                        ? const Color(0xFF1EB74D)
                                                        : const Color(0xFF0C0C0C),
                                                    fontSize: 17,
                                                    fontWeight: isSelected
                                                        ? FontWeight.w600
                                                        : FontWeight.w400,
                                                    height: 1.29,
                                                  ),
                                                ),
                                              ),
                                              if (isSelected)
                                                const Icon(
                                                  Icons.check_circle_rounded,
                                                  color: Color(0xFF1EB74D),
                                                  size: 20,
                                                ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ),

              // Sticky Bottom Bar with Two Buttons from Figma
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 10,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Button 1: "Моего города нет в списке"
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF1EB74D),
                          side: const BorderSide(
                            color: Color(0xFF1EB74D),
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _showAddCustomCitySheet,
                        child: const Text(
                          'Моего города нет в списке',
                          style: TextStyle(
                            color: Color(0xFF1EB74D),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Button 2: "Продолжить"
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: _selectedCity == null
                          ? Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF6F6F7),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE4E5E6),
                                ),
                              ),
                              child: const Text(
                                'Продолжить',
                                style: TextStyle(
                                  color: Color(0xFF95969C),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          : ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1EB74D),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: _onContinue,
                              child: Text(
                                'Продолжить (${_selectedCity!})',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
