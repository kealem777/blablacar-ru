import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/config/app_config.dart';
import '../../../core/widgets/app_media.dart';
import 'driver_vehicles_screen.dart';

/// Screen: "Добавление нового ТС" (Add / Edit Vehicle)
/// Returns a [DriverVehicleItem] when saved.
class DriverAddVehicleScreen extends ConsumerStatefulWidget {
  final DriverVehicleItem? initialVehicle;

  const DriverAddVehicleScreen({
    super.key,
    this.initialVehicle,
  });

  @override
  ConsumerState<DriverAddVehicleScreen> createState() =>
      _DriverAddVehicleScreenState();
}

class _DriverAddVehicleScreenState
    extends ConsumerState<DriverAddVehicleScreen> {
  static const Map<String, List<String>> _brandsAndModels = {
    'Abarth': ['500', '595', '695'],
    'AC Cars': ['Cobra', 'Ace'],
    'Acura': ['MDX', 'RDX', 'TLX'],
    'Alfa Romeo': ['Giulia', 'Stelvio', 'Tonale'],
    'Alpina': ['B3', 'B5', 'XB7'],
    'Ariel': ['Atom', 'Nomad'],
    'Aston Martin': ['DB11', 'DBX', 'Vantage'],
    'Audi': ['A4', 'A6', 'Q5', 'Q7'],
    'BMW': ['3 Series', '5 Series', 'X3', 'X5'],
    'Bugatti': ['Chiron', 'Veyron'],
    'Chery': ['Tiggo 4', 'Tiggo 7 Pro', 'Tiggo 8 Pro', 'Arrizo 8'],
    'Chevrolet': ['Camaro', 'Cruze', 'Aveo', 'Lacetti', 'Captiva', 'Cobalt', 'Niva'],
    'Ford': ['Focus', 'Mondeo', 'Kuga', 'Transit'],
    'Geely': ['Coolray', 'Atlas Pro', 'Monjaro', 'Emgrand'],
    'Haval': ['Jolion', 'F7', 'Dargo', 'M6'],
    'Honda': ['Civic', 'Accord', 'CR-V'],
    'Hyundai': ['Solaris', 'Elantra', 'Sonata', 'Tucson'],
    'Infiniti': [
      'EX',
      'FX',
      'G',
      'I',
      'J',
      'JX',
      'M',
      'Q30',
      'Q40',
      'Q45',
      'Q50',
      'Q60',
      'Q70',
      'QX50',
      'QX60',
      'QX80',
    ],
    'Isuzu': ['D-Max', 'MU-X'],
    'Iveco': ['Daily', 'Eurocargo'],
    'Kia': ['Rio', 'K5', 'Sportage', 'Ceed'],
    'Lada (ВАЗ)': ['Granta', 'Vesta', 'Largus', 'Niva Travel', 'Niva Legend'],
    'Lexus': ['ES', 'IS', 'RX', 'LX'],
    'Mazda': ['3', '6', 'CX-5', 'CX-9'],
    'Mercedes-Benz': ['E-Class', 'V-Class', 'Sprinter'],
    'Mitsubishi': ['Lancer', 'Outlander', 'Pajero', 'ASX'],
    'Nissan': ['Almera', 'Qashqai', 'X-Trail', 'Teana'],
    'Renault': ['Logan', 'Sandero', 'Duster', 'Kaptur', 'Arkana'],
    'Skoda': ['Rapid', 'Octavia', 'Kodiaq', 'Superb'],
    'Solaris': ['StarLiner', 'Urbino'],
    'Toyota': ['Camry', 'Corolla', 'RAV4', 'Land Cruiser'],
    'Volkswagen': ['Polo', 'Passat', 'Tiguan', 'Caravelle'],
    'ГАЗ': ['Газель Next', 'Соболь', 'Волга'],
    'ПАЗ': ['3205', 'Вектор Next'],
    'УАЗ': ['Патриот', 'Хантер', 'Буханка'],
  };

  static const List<String> _quickColors = [
    'Белый',
    'Чёрный',
    'Серебристый',
    'Серый',
    'Синий',
    'Красный',
    'Жёлтый',
    'Зелёный',
  ];

  String? _selectedBrand;
  String? _selectedModel;
  String? _selectedType = 'Легковой'; // 'Легковой' or 'Автобус'
  bool _photoAdded = false;
  bool _stsAdded = false;
  bool _showValidationErrors = false;
  Uint8List? _photoBytes;
  Uint8List? _stsBytes;
  String? _existingPhotoUrl;
  String? _existingStsUrl;
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _capacityController = TextEditingController();
  final FocusNode _capacityFocus = FocusNode();
  final TextEditingController _plateController = TextEditingController();
  final FocusNode _plateFocus = FocusNode();
  final TextEditingController _colorController = TextEditingController();
  final FocusNode _colorFocus = FocusNode();

  Future<void> _pickVehiclePhoto(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photoBytes = bytes;
        _existingPhotoUrl = null;
        _photoAdded = true;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось открыть камеру/файлы: $e'),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _capacityFocus.addListener(() {
      if (mounted) setState(() {});
    });
    _capacityController.addListener(() {
      if (mounted) setState(() {});
    });
    _plateFocus.addListener(() {
      if (mounted) setState(() {});
    });
    _plateController.addListener(() {
      if (mounted) setState(() {});
    });
    _colorFocus.addListener(() {
      if (mounted) setState(() {});
    });
    _colorController.addListener(() {
      if (mounted) setState(() {});
    });
    final v = widget.initialVehicle;
    if (v != null) {
      final rawName = v.modelName.trim();
      String? matchedBrand;
      for (final key in _brandsAndModels.keys) {
        if (rawName.toLowerCase().startsWith('${key.toLowerCase()} ')) {
          matchedBrand = key;
          break;
        }
      }
      if (matchedBrand != null) {
        _selectedBrand = matchedBrand;
        _selectedModel = rawName.substring(matchedBrand.length).trim();
      } else {
        final parts = rawName.split(RegExp(r'\s+'));
        _selectedBrand = parts.isNotEmpty && parts.first.isNotEmpty ? parts.first : null;
        _selectedModel = parts.length > 1 ? parts.sublist(1).join(' ') : null;
      }
      _selectedType = v.vehicleType;
      _capacityController.text = '${v.seatsCount}';
      _plateController.text = v.plateNumber;
      _colorController.text = v.color;
      _photoBytes = v.photoBytes;
      _stsBytes = v.stsBytes;
      _existingPhotoUrl = AppConfig.resolveMediaUrl(v.photoUrl);
      _existingStsUrl = AppConfig.resolveMediaUrl(v.stsDocumentUrl);
      _photoAdded = _photoBytes != null || _existingPhotoUrl != null;
      _stsAdded = _stsBytes != null || _existingStsUrl != null;
    }
  }

  @override
  void dispose() {
    _capacityController.dispose();
    _capacityFocus.dispose();
    _plateController.dispose();
    _plateFocus.dispose();
    _colorController.dispose();
    _colorFocus.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _selectedBrand != null &&
      _selectedModel != null &&
      _plateController.text.trim().length >= 2 &&
      _selectedType != null;

  void _pickBrand() {
    final searchController = TextEditingController();
    String query = '';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      barrierColor: const Color(0x660C0C0C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final filtered = _brandsAndModels.keys
                .where((b) => b.toLowerCase().contains(query.toLowerCase()))
                .toList()
              ..sort();

            final Map<String, List<String>> grouped = {};
            for (final brand in filtered) {
              final letter = brand[0].toUpperCase();
              grouped.putIfAbsent(letter, () => []).add(brand);
            }
            final letters = grouped.keys.toList()..sort();
            final hasQuery = query.isNotEmpty;

            return SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.80,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Center(
                        child: Container(
                          width: 43,
                          height: 5,
                          decoration: BoxDecoration(
                            color: const Color(0xFFCACBCE),
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Выбрать марку автомобиля',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 17,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w700,
                          height: 1.29,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Search bar (green accent when active/typing)
                      Container(
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: hasQuery
                                  ? const Color(0xFF1EB74D)
                                  : const Color(0xFFE4E5E6),
                              width: 1,
                            ),
                          ),
                        ),
                        child: TextField(
                          controller: searchController,
                          cursorColor: const Color(0xFF1EB74D),
                          onChanged: (val) =>
                              setModalState(() => query = val.trim()),
                          style: const TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                          ),
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: hasQuery
                                  ? const Color(0xFF1EB74D)
                                  : const Color(0xFF95969C),
                            ),
                            suffixIcon: hasQuery
                                ? IconButton(
                                    onPressed: () {
                                      searchController.clear();
                                      setModalState(() => query = '');
                                    },
                                    icon: const Icon(
                                      Icons.cancel_rounded,
                                      size: 18,
                                      color: Color(0xFF0C0C0C),
                                    ),
                                  )
                                : null,
                            hintText: 'Марка автомобиля',
                            hintStyle: const TextStyle(
                              color: Color(0x7F0C0C0C),
                              fontSize: 15,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w400,
                            ),
                            border: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Alphabetical list
                      Expanded(
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: letters.length + (hasQuery ? 1 : 0),
                          itemBuilder: (_, idx) {
                            if (hasQuery && idx == 0) {
                              return InkWell(
                                onTap: () {
                                  setState(() {
                                    if (_selectedBrand != query) {
                                      _selectedBrand = query;
                                      _selectedModel = null;
                                    }
                                    _showValidationErrors = false;
                                  });
                                  Navigator.pop(ctx);
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color: Color(0xFFE4E5E6),
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.add_circle_outline_rounded,
                                        size: 20,
                                        color: Color(0xFF1EB74D),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Выбрать «$query»',
                                          style: const TextStyle(
                                            color: Color(0xFF1EB74D),
                                            fontSize: 15,
                                            fontFamily: 'Gilroy',
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                            final letter = letters[hasQuery ? idx - 1 : idx];
                            final items = grouped[letter]!;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(top: 8, bottom: 10),
                                  child: Text(
                                    letter,
                                    style: const TextStyle(
                                      color: Color(0xFF070C13),
                                      fontSize: 17,
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w400,
                                      height: 1.29,
                                    ),
                                  ),
                                ),
                                ...items.map((brand) {
                                  final isSelected = _selectedBrand == brand;
                                  return InkWell(
                                    onTap: () {
                                      setState(() {
                                        if (_selectedBrand != brand) {
                                          _selectedBrand = brand;
                                          _selectedModel = null;
                                        }
                                      });
                                      Navigator.pop(ctx);
                                    },
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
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
                                            Icons.directions_car_rounded,
                                            size: 20,
                                            color: Color(0xFF0C0C0C),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              brand,
                                              style: const TextStyle(
                                                color: Color(0xFF070C13),
                                                fontSize: 15,
                                                fontFamily: 'Gilroy',
                                                fontWeight: FontWeight.w400,
                                                height: 1.33,
                                              ),
                                            ),
                                          ),
                                          if (isSelected)
                                            const Icon(
                                              Icons.check_rounded,
                                              size: 18,
                                              color: Color(0xFF1EB74D),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _pickModel() {
    if (_selectedBrand == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Сначала выберите марку автомобиля'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    final models = _brandsAndModels[_selectedBrand] ?? [];
    final searchController = TextEditingController();
    String query = '';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      barrierColor: const Color(0x660C0C0C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final filtered = models
                .where((m) => m.toLowerCase().contains(query.toLowerCase()))
                .toList();
            final hasQuery = query.isNotEmpty;

            return SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.80,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Center(
                        child: Container(
                          width: 43,
                          height: 5,
                          decoration: BoxDecoration(
                            color: const Color(0xFFCACBCE),
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Выбрать модель $_selectedBrand',
                        style: const TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 17,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w700,
                          height: 1.29,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Search bar
                      Container(
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: hasQuery
                                  ? const Color(0xFF1EB74D)
                                  : const Color(0xFFE4E5E6),
                              width: 1,
                            ),
                          ),
                        ),
                        child: TextField(
                          controller: searchController,
                          cursorColor: const Color(0xFF1EB74D),
                          onChanged: (val) =>
                              setModalState(() => query = val.trim()),
                          style: const TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                          ),
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: hasQuery
                                  ? const Color(0xFF1EB74D)
                                  : const Color(0xFF95969C),
                            ),
                            suffixIcon: hasQuery
                                ? IconButton(
                                    onPressed: () {
                                      searchController.clear();
                                      setModalState(() => query = '');
                                    },
                                    icon: const Icon(
                                      Icons.cancel_rounded,
                                      size: 18,
                                      color: Color(0xFF0C0C0C),
                                    ),
                                  )
                                : null,
                            hintText: 'Модель автомобиля',
                            hintStyle: const TextStyle(
                              color: Color(0x7F0C0C0C),
                              fontSize: 15,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w400,
                            ),
                            border: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Models list
                      Expanded(
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: filtered.length + (hasQuery ? 1 : 0),
                          itemBuilder: (_, idx) {
                            if (hasQuery && idx == 0) {
                              return InkWell(
                                onTap: () {
                                  setState(() {
                                    _selectedModel = query;
                                    _showValidationErrors = false;
                                  });
                                  Navigator.pop(ctx);
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color: Color(0xFFE4E5E6),
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.add_circle_outline_rounded,
                                        size: 20,
                                        color: Color(0xFF1EB74D),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Выбрать «$query»',
                                          style: const TextStyle(
                                            color: Color(0xFF1EB74D),
                                            fontSize: 15,
                                            fontFamily: 'Gilroy',
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                            final model = filtered[hasQuery ? idx - 1 : idx];
                            final isSelected = _selectedModel == model;
                            return InkWell(
                              onTap: () {
                                setState(() => _selectedModel = model);
                                Navigator.pop(ctx);
                              },
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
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
                                    Expanded(
                                      child: Text(
                                        model,
                                        style: const TextStyle(
                                          color: Color(0xFF070C13),
                                          fontSize: 15,
                                          fontFamily: 'Gilroy',
                                          fontWeight: FontWeight.w400,
                                          height: 1.33,
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      const Icon(
                                        Icons.check_rounded,
                                        size: 18,
                                        color: Color(0xFF1EB74D),
                                      ),
                                  ],
                                ),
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
          },
        );
      },
    );
  }

  void _showPhotoUploadSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFF1F2F3),
      barrierColor: const Color(0x660C0C0C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 43,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCACBCE),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Загрузка фотографии',
                  style: TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 17,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w700,
                    height: 1.29,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildPhotoSourceCard(
                        icon: Icons.camera_alt_rounded,
                        label: 'Камера',
                        onTap: () {
                          Navigator.pop(ctx);
                          _pickVehiclePhoto(ImageSource.camera);
                        },
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _buildPhotoSourceCard(
                        icon: Icons.folder_rounded,
                        label: 'Файлы',
                        onTap: () {
                          Navigator.pop(ctx);
                          _pickVehiclePhoto(ImageSource.gallery);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPhotoSourceCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF1EB74D),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 24, color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 15,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w400,
                  height: 1.33,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onSubmit() async {
    final plate = _plateController.text.trim().toUpperCase();
    if (_selectedBrand == null || _selectedModel == null || plate.length < 2) {
      setState(() => _showValidationErrors = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Выберите марку, модель и введите госномер автомобиля'),
          backgroundColor: Color(0xFFEB4244),
        ),
      );
      return;
    }
    _selectedType ??= 'Легковой';

    if (!_stsAdded) {
      final stsBytes = await Navigator.of(context).push<Uint8List?>(
        MaterialPageRoute(
          builder: (_) => const DriverVehicleStsScreen(),
        ),
      );
      if (!mounted || stsBytes == null) return;
      _stsBytes = stsBytes;
      _existingStsUrl = null;
      _stsAdded = true;
    }

    final isBus = _selectedType == 'Автобус';
    final parsedSeats = int.tryParse(_capacityController.text.trim());
    final modelFull = '$_selectedBrand $_selectedModel';

    if (!mounted) return;
    Navigator.of(context).pop(
      DriverVehicleItem(
        id: widget.initialVehicle?.id,
        modelName: modelFull,
        plateNumber: plate,
        color: _colorController.text.trim(),
        seatsCount: parsedSeats ?? (isBus ? 24 : 4),
        vehicleType: _selectedType!,
        isVerified: true,
        photoBytes: _photoBytes,
        photoUrl: _photoAdded ? _existingPhotoUrl : null,
        stsBytes: _stsBytes,
        stsDocumentUrl: _stsAdded ? _existingStsUrl : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialVehicle != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F3),
                border: Border(
                  bottom: BorderSide(
                    color: Color(0xFFE4E5E6),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF7F7F8),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: Color(0xFF0C0C0C),
                        size: 24,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      isEditing ? 'Редактирование ТС' : 'Добавление нового ТС',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF0C0C0C),
                        fontSize: 20,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w700,
                        height: 1.20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),

            // Body
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(top: 20, bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section: Информация об автомобиле
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Информация об автомобиле',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
                          height: 1.33,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          _buildSelectorRow(
                            placeholder: 'Марка',
                            value: _selectedBrand,
                            hasError:
                                _showValidationErrors && _selectedBrand == null,
                            onTap: _pickBrand,
                          ),
                          const SizedBox(height: 11),
                          _buildSelectorRow(
                            placeholder: 'Модель',
                            value: _selectedModel,
                            hasError:
                                _showValidationErrors && _selectedModel == null,
                            onTap: _pickModel,
                          ),
                          const SizedBox(height: 11),
                          Container(
                            width: double.infinity,
                            height: 52,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: _capacityFocus.hasFocus
                                      ? const Color(0xFF0C0C0C)
                                      : const Color(0xFFE4E5E6),
                                  width: 1,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _capacityController,
                                    focusNode: _capacityFocus,
                                    keyboardType: TextInputType.number,
                                    cursorColor: const Color(0xFF0C0C0C),
                                    style: const TextStyle(
                                      color: Color(0xFF0C0C0C),
                                      fontSize: 15,
                                      fontFamily: 'Gilroy',
                                      fontWeight: FontWeight.w400,
                                    ),
                                    decoration: InputDecoration(
                                      labelText: 'Вместимость',
                                      labelStyle: TextStyle(
                                        color: _capacityFocus.hasFocus
                                            ? const Color(0xFF0C0C0C)
                                            : const Color(0x7F0C0C0C),
                                        fontSize: 15,
                                        fontFamily: 'Gilroy',
                                        fontWeight: FontWeight.w400,
                                      ),
                                      floatingLabelStyle: TextStyle(
                                        color: _capacityFocus.hasFocus
                                            ? const Color(0xFF0C0C0C)
                                            : const Color(0x7F0C0C0C),
                                        fontSize: 12,
                                        fontFamily: 'Gilroy',
                                        fontWeight: FontWeight.w400,
                                      ),
                                      border: InputBorder.none,
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                Text(
                                  'мест',
                                  style: TextStyle(
                                    color: _capacityFocus.hasFocus ||
                                            _capacityController.text.isNotEmpty
                                        ? const Color(0xFF0C0C0C)
                                        : const Color(0x7F0C0C0C),
                                    fontSize: 13,
                                    fontFamily: 'Gilroy',
                                    fontWeight: FontWeight.w400,
                                    height: 1.38,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 11),
                          Container(
                            width: double.infinity,
                            height: 52,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: (_showValidationErrors &&
                                          _plateController.text.trim().length < 2)
                                      ? const Color(0xFFEB4244)
                                      : (_plateFocus.hasFocus
                                          ? const Color(0xFF0C0C0C)
                                          : const Color(0xFFE4E5E6)),
                                  width: 1,
                                ),
                              ),
                            ),
                            child: TextField(
                              controller: _plateController,
                              focusNode: _plateFocus,
                              textCapitalization: TextCapitalization.characters,
                              cursorColor: const Color(0xFF0C0C0C),
                              style: const TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Госномер (например, А 123 ВС 77)',
                                labelStyle: TextStyle(
                                  color: _plateFocus.hasFocus
                                      ? const Color(0xFF0C0C0C)
                                      : const Color(0x7F0C0C0C),
                                  fontSize: 15,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w400,
                                ),
                                floatingLabelStyle: TextStyle(
                                  color: _plateFocus.hasFocus
                                      ? const Color(0xFF0C0C0C)
                                      : const Color(0x7F0C0C0C),
                                  fontSize: 12,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w400,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(height: 11),
                          Container(
                            width: double.infinity,
                            height: 52,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: _colorFocus.hasFocus
                                      ? const Color(0xFF0C0C0C)
                                      : const Color(0xFFE4E5E6),
                                  width: 1,
                                ),
                              ),
                            ),
                            child: TextField(
                              controller: _colorController,
                              focusNode: _colorFocus,
                              textCapitalization: TextCapitalization.sentences,
                              cursorColor: const Color(0xFF0C0C0C),
                              style: const TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Цвет автомобиля (например, Жёлтый)',
                                labelStyle: TextStyle(
                                  color: _colorFocus.hasFocus
                                      ? const Color(0xFF0C0C0C)
                                      : const Color(0x7F0C0C0C),
                                  fontSize: 15,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w400,
                                ),
                                floatingLabelStyle: TextStyle(
                                  color: _colorFocus.hasFocus
                                      ? const Color(0xFF0C0C0C)
                                      : const Color(0x7F0C0C0C),
                                  fontSize: 12,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w400,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 32,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _quickColors.length,
                              separatorBuilder: (_, _) => const SizedBox(width: 6),
                              itemBuilder: (_, idx) {
                                final c = _quickColors[idx];
                                final selected = _colorController.text.trim().toLowerCase() == c.toLowerCase();
                                return ChoiceChip(
                                  label: Text(
                                    c,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontFamily: 'Gilroy',
                                      color: selected ? const Color(0xFF1EB74D) : const Color(0xFF0C0C0C),
                                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                    ),
                                  ),
                                  selected: selected,
                                  selectedColor: const Color(0xFFE8F8ED),
                                  backgroundColor: const Color(0xFFF7F7F8),
                                  side: BorderSide(
                                    color: selected ? const Color(0xFF1EB74D) : const Color(0xFFE4E5E6),
                                  ),
                                  showCheckmark: false,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  padding: const EdgeInsets.symmetric(horizontal: 6),
                                  onSelected: (_) => setState(() => _colorController.text = c),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 11),
                          if (_photoAdded)
                            SizedBox(
                              width: double.infinity,
                              height: 175,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  AppVehiclePhoto(
                                    height: 175,
                                    borderRadius: BorderRadius.circular(8),
                                    memoryBytes: _photoBytes,
                                    photoUrl: _existingPhotoUrl,
                                    modelName: '$_selectedBrand $_selectedModel',
                                    colorLabel: _colorController.text.trim(),
                                    isBus: _selectedType == 'Автобус',
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: GestureDetector(
                                      onTap: () => setState(() {
                                        _photoAdded = false;
                                        _photoBytes = null;
                                        _existingPhotoUrl = null;
                                      }),
                                      child: Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.85),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        alignment: Alignment.center,
                                        child: const Icon(
                                          Icons.close_rounded,
                                          size: 16,
                                          color: Color(0xFF0C0C0C),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            InkWell(
                              onTap: _showPhotoUploadSheet,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                width: double.infinity,
                                height: 36,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: const Color(0xFF1EB74D),
                                    width: 1,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_rounded,
                                      size: 16,
                                      color: Color(0xFF1EB74D),
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Добавить фото',
                                      style: TextStyle(
                                        color: Color(0xFF1EB74D),
                                        fontSize: 12,
                                        fontFamily: 'Gilroy',
                                        fontWeight: FontWeight.w500,
                                        height: 1.33,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Section: Тип
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Тип',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
                          height: 1.33,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildTypeCard(
                              title: 'Легковой',
                              icon: Icons.directions_car_rounded,
                              isSelected: _selectedType == 'Легковой',
                              onTap: () =>
                                  setState(() => _selectedType = 'Легковой'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTypeCard(
                              title: 'Автобус',
                              icon: Icons.directions_bus_rounded,
                              isSelected: _selectedType == 'Автобус',
                              onTap: () =>
                                  setState(() => _selectedType = 'Автобус'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Section: Подтверждающие документы
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Подтверждающие документы',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
                          height: 1.33,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Text(
                              'СТС (свидетельство о регистрации)',
                              style: TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          InkWell(
                            onTap: () async {
                              final uploaded = await Navigator.of(context)
                                  .push<Uint8List?>(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const DriverVehicleStsScreen(),
                                ),
                              );
                              if (uploaded != null && mounted) {
                                setState(() {
                                  _stsBytes = uploaded;
                                  _stsAdded = true;
                                });
                              }
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              height: 32,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _stsAdded
                                    ? const Color(0xFFE8F8ED)
                                    : Colors.transparent,
                                border: Border.all(
                                  color: const Color(0xFF1EB74D),
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _stsAdded ? 'Добавлен' : 'Добавить',
                                style: const TextStyle(
                                  color: Color(0xFF1EB74D),
                                  fontSize: 12,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w500,
                                  height: 1.33,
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

            // Bottom Submit Button
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F3),
                border: Border(
                  top: BorderSide(
                    color: Color(0xFFE4E5E6),
                    width: 1,
                  ),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: InkWell(
                onTap: _onSubmit,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _canSubmit
                        ? const Color(0xFF1EB74D)
                        : const Color(0xFFE8F8ED),
                    border: _canSubmit
                        ? null
                        : Border.all(
                            color: const Color(0xFF1EB74D),
                            width: 1,
                          ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isEditing ? 'Сохранить' : 'Добавить',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _canSubmit
                          ? Colors.white
                          : const Color(0xFF1EB74D),
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w600,
                      height: 1.33,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectorRow({
    required String placeholder,
    required String? value,
    required VoidCallback onTap,
    bool hasError = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: hasError
                  ? const Color(0xFFEB4244)
                  : const Color(0xFFE4E5E6),
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: value != null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          placeholder,
                          style: const TextStyle(
                            color: Color(0x7F0C0C0C),
                            fontSize: 12,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                            height: 1.33,
                          ),
                        ),
                        Text(
                          value,
                          style: const TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                            height: 1.33,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      placeholder,
                      style: const TextStyle(
                        color: Color(0x7F0C0C0C),
                        fontSize: 15,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w400,
                        height: 1.33,
                      ),
                    ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: Color(0xFF0C0C0C),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeCard({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0x1E1EB74D) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF1EB74D)
                : Colors.transparent,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 28,
              color: const Color(0xFF0C0C0C),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF0C0C0C),
                fontSize: 15,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen: "СТС" (Camera / Gallery capture flow for vehicle registration document)
/// Returns [Uint8List] image bytes when a document photo is captured/selected.
class DriverVehicleStsScreen extends StatefulWidget {
  const DriverVehicleStsScreen({super.key, this.initialBytes});

  final Uint8List? initialBytes;

  @override
  State<DriverVehicleStsScreen> createState() => _DriverVehicleStsScreenState();
}

class _DriverVehicleStsScreenState extends State<DriverVehicleStsScreen> {
  final ImagePicker _picker = ImagePicker();
  late Uint8List? _stsBytes = widget.initialBytes;
  bool _isPicking = false;

  Future<void> _pickSts(ImageSource source) async {
    if (_isPicking) return;
    setState(() => _isPicking = true);
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 80,
      );
      if (!mounted) return;
      if (file != null) {
        final bytes = await file.readAsBytes();
        if (!mounted) return;
        setState(() => _stsBytes = bytes);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось открыть камеру или галерею: $e'),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F3),
                border: Border(
                  bottom: BorderSide(
                    color: Color(0xFFE4E5E6),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop<Uint8List?>(null),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF7F7F8),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: Color(0xFF0C0C0C),
                        size: 24,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'СТС',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF0C0C0C),
                        fontSize: 20,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w700,
                        height: 1.20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),

            if (_stsBytes == null) ...[
              const Expanded(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.badge_outlined,
                          size: 56,
                          color: Color(0xFF1EB74D),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'СТС (свидетельство о регистрации)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 17,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w700,
                            height: 1.29,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Сфотографируйте СТС или выберите готовое фото из галереи',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0x7F0C0C0C),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                            height: 1.33,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F2F3),
                  border: Border(
                    top: BorderSide(color: Color(0xFFE4E5E6), width: 1),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed:
                            _isPicking ? null : () => _pickSts(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_rounded, size: 20),
                        label: Text(
                          _isPicking ? 'Открываем камеру...' : 'Сделать фото',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w600,
                            height: 1.33,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1EB74D),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed:
                            _isPicking ? null : () => _pickSts(ImageSource.gallery),
                        icon: const Icon(
                          Icons.photo_library_rounded,
                          size: 20,
                          color: Color(0xFF0C0C0C),
                        ),
                        label: const Text(
                          'Выбрать из галереи',
                          style: TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE4E5E6)),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              const SizedBox(height: 12),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Проверьте фото документа СТС',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0x7F0C0C0C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      color: const Color(0xFF222429),
                      child: Image.memory(
                        _stsBytes!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F2F3),
                  border: Border(
                    top: BorderSide(color: Color(0xFFE4E5E6), width: 1),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.of(context).pop<Uint8List?>(_stsBytes),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1EB74D),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Использовать это фото',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isPicking
                                ? null
                                : () => _pickSts(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt_rounded,
                                size: 18, color: Color(0xFF0C0C0C)),
                            label: const Text(
                              'Переснять',
                              style: TextStyle(color: Color(0xFF0C0C0C)),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFE4E5E6)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isPicking
                                ? null
                                : () => _pickSts(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_rounded,
                                size: 18, color: Color(0xFF0C0C0C)),
                            label: const Text(
                              'Галерея',
                              style: TextStyle(color: Color(0xFF0C0C0C)),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFE4E5E6)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
