import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blablacar_ru/features/onboarding/presentation/role_selection_screen.dart';
import 'package:blablacar_ru/features/auth/presentation/phone_auth_screen.dart';
import 'package:blablacar_ru/features/legal/presentation/terms_of_use_screen.dart';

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
      _searchController.text = city;
      _searchQuery = city;
      _searchFocusNode.unfocus();
    });
  }

  void _onNext() {
    if (_selectedCity == null) return;

    if (widget.onCitySelected != null) {
      widget.onCitySelected!(_selectedCity!);
    } else {
      final city = _selectedCity!;
      final role = widget.role ?? UserTripRole.passenger;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (termsCtx) => TermsOfUseScreen(
            showAcceptButton: true,
            onAccept: () {
              Navigator.push(
                termsCtx,
                MaterialPageRoute(
                  builder: (_) => PhoneAuthScreen(
                    selectedCity: city,
                    role: role,
                  ),
                ),
              );
            },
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
            bottom: MediaQuery.of(ctx).viewInsets.bottom +
                MediaQuery.of(ctx).padding.bottom +
                24,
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
                    borderSide: const BorderSide(
                      color: Color(0xFF1EB74D),
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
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
    final isFocused = _isSearchFocused;
    final hasSelection = _selectedCity != null;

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
              // Header matching Figma: "Выберите ваш город"
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 8, bottom: 12),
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

              // Subtitle & Search Input matching Figma
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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

                    // Search Input Bar
                    // When focused: green bottom border & green icon (Выбор города 2.png)
                    // When unfocused: grey bottom border & grey icon (Выбор города 1, 3, 4.png)
                    Container(
                      height: 38,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: isFocused
                                ? const Color(0xFF1EB74D)
                                : const Color(0xFFE4E5E6),
                            width: isFocused ? 1.5 : 1.0,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: isFocused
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
                                  if (_selectedCity != val) {
                                    _selectedCity = null;
                                  }
                                });
                              },
                              style: const TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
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
                          if (_searchController.text.isNotEmpty && isFocused)
                            GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _selectedCity = null;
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

              const SizedBox(height: 16),

              // City List Card matching Figma: ShapeDecoration(color: Colors.white, borderRadius: 12)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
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
                                    const SizedBox(height: 12),
                                    OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor:
                                            const Color(0xFF1EB74D),
                                        side: const BorderSide(
                                          color: Color(0xFF1EB74D),
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      onPressed: _showAddCustomCitySheet,
                                      child: const Text(
                                        'Моего города нет в списке',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final letter = filtered.keys.elementAt(index);
                                final cities = filtered[letter]!;

                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color: Color(0xFFE4E5E6),
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Alphabet Badge matching Figma:
                                      // padding: horizontal 12, vertical 4, color: #F3F3F3, borderRadius: 12
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF3F3F3),
                                          borderRadius:
                                              BorderRadius.circular(12),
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
                                      const SizedBox(height: 16),

                                      // Cities in Group
                                      ...cities.map((city) {
                                        final isSelected =
                                            _selectedCity == city;
                                        return InkWell(
                                          onTap: () => _selectCity(city),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 10,
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    city,
                                                    style: TextStyle(
                                                      color: isSelected
                                                          ? const Color(
                                                              0xFF1EB74D)
                                                          : const Color(
                                                              0xFF0C0C0C),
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
                                                    Icons.check_rounded,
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
              ),

              // Bottom Area:
              // When city is selected, shows sticky green "Далее" button (Выбор города 4.png)
              if (hasSelection)
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F2F3),
                    border: Border(
                      top: BorderSide(
                        width: 1,
                        color: Color(0xFFE4E5E6),
                      ),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1EB74D),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _onNext,
                      child: const Text(
                        'Далее',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                )
              else
                // When not selected yet: subtle suggestion link
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  alignment: Alignment.center,
                  child: TextButton(
                    onPressed: _showAddCustomCitySheet,
                    child: const Text(
                      'Моего города нет в списке',
                      style: TextStyle(
                        color: Color(0xFF1EB74D),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
