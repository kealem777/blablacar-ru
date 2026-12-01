import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:blablacar_ru/core/providers/app_providers.dart';
import 'package:blablacar_ru/core/widgets/app_media.dart';
import 'package:blablacar_ru/features/onboarding/presentation/role_selection_screen.dart';
import 'package:blablacar_ru/features/auth/presentation/profile_loading_screen.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  final String selectedCity;
  final UserTripRole role;

  const ProfileSetupScreen({
    super.key,
    required this.phoneNumber,
    this.selectedCity = 'Москва',
    this.role = UserTripRole.passenger,
  });

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();
  final ImagePicker _picker = ImagePicker();
  bool _isFocused = false;
  Uint8List? _selectedPhotoBytes;

  Future<void> _pickAvatar(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _selectedPhotoBytes = bytes);
      ref.read(localAvatarBytesProvider.notifier).setBytes(bytes);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось выбрать фото: $e'),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _nameFocusNode.addListener(() {
      setState(() {
        _isFocused = _nameFocusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  bool get _canProceed => _nameController.text.trim().isNotEmpty;

  void _showPhotoSourceBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF1F2F3),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag handle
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

                // Title: Загрузка фотографии
                const Text(
                  'Загрузка фотографии',
                  style: TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.29,
                  ),
                ),
                const SizedBox(height: 16),

                // Row: Камера / Галерея
                Row(
                  children: [
                    // Camera card
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          _pickAvatar(ImageSource.camera);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1EB74D),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.camera_alt_rounded,
                                    size: 24,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Камера',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF0C0C0C),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  height: 1.33,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    // Gallery card
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          _pickAvatar(ImageSource.gallery);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1EB74D),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.image_rounded,
                                    size: 24,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Галерея',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF0C0C0C),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  height: 1.33,
                                ),
                              ),
                            ],
                          ),
                        ),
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

  void _onNext() {
    if (!_canProceed) return;

    final name = _nameController.text.trim();
    if (_selectedPhotoBytes != null) {
      ref.read(localAvatarBytesProvider.notifier).setBytes(_selectedPhotoBytes);
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileLoadingScreen(
          userName: name,
          phoneNumber: widget.phoneNumber,
          selectedCity: widget.selectedCity,
          role: widget.role,
          avatarUrl: null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _nameController.text.isNotEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF1F2F3),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F2F3),
        body: SafeArea(
          child: Column(
            children: [
              // Header matching Figma: round ID badge icon on left + "Создайте свой профиль"
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Color(0xFFE4E5E6),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F7F8),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Icon(
                          Icons.badge_outlined,
                          size: 20,
                          color: Color(0xFF0C0C0C),
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Создайте свой профиль',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48), // Balance spacing
                  ],
                ),
              ),

              // Content Body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),

                      // Subtitle matching Figma
                      const Text(
                        'Создайте профиль и найдите подходящую поездку',
                        style: TextStyle(
                          color: Color(0x7F0C0C0C),
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          height: 1.33,
                        ),
                      ),

                      const SizedBox(height: 36),

                      // Avatar 96x96 with edit badge matching Figma exactly
                      Center(
                        child: GestureDetector(
                          onTap: _showPhotoSourceBottomSheet,
                          child: SizedBox(
                            width: 96,
                            height: 96,
                            child: Stack(
                              children: [
                                _selectedPhotoBytes != null
                                    ? AppUserAvatar(
                                        size: 96,
                                        name: _nameController.text.trim(),
                                        memoryBytes: _selectedPhotoBytes,
                                      )
                                    : Container(
                                        width: 96,
                                        height: 96,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFF3F3F3),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Center(
                                          child: Icon(
                                            Icons.person_rounded,
                                            size: 54,
                                            color: Color(0xFF8E8E93),
                                          ),
                                        ),
                                      ),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1EB74D),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.edit,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 36),

                      // "Имя" Input Field with line border matching Figma & screenshots
                      GestureDetector(
                        onTap: () => _nameFocusNode.requestFocus(),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: _isFocused
                                    ? const Color(0xFF0C0C0C)
                                    : const Color(0xFFE4E5E6),
                                width: 1.0,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (hasText || _isFocused)
                                Text(
                                  'Имя',
                                  style: TextStyle(
                                    color: _isFocused
                                        ? const Color(0xFF0C0C0C)
                                        : const Color(0x7F0C0C0C),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    height: 1.33,
                                  ),
                                ),
                              TextField(
                                controller: _nameController,
                                focusNode: _nameFocusNode,
                                cursorColor: const Color(0xFF0C0C0C),
                                cursorWidth: 1.5,
                                style: const TextStyle(
                                  color: Color(0xFF0C0C0C),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  height: 1.33,
                                ),
                                decoration: InputDecoration(
                                  hintText: (hasText || _isFocused) ? null : 'Имя',
                                  hintStyle: const TextStyle(
                                    color: Color(0x7F0C0C0C),
                                    fontSize: 17,
                                    fontWeight: FontWeight.w400,
                                    height: 1.29,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                                ),
                                onChanged: (_) => setState(() {}),
                                onSubmitted: (_) => _onNext(),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Phone block (verified phone linked to this new profile)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: Color(0xFFE4E5E6),
                              width: 1.0,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Телефон',
                              style: TextStyle(
                                color: Color(0x7F0C0C0C),
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    widget.phoneNumber,
                                    style: const TextStyle(
                                      color: Color(0xFF0C0C0C),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      height: 1.33,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 18,
                                  color: Color(0xFF1EB74D),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Sticky Bottom Button "Далее" matching Figma
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Color(0xFFE4E5E6),
                      width: 1,
                    ),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _canProceed
                          ? const Color(0xFF1EB74D)
                          : Colors.transparent,
                      foregroundColor: _canProceed
                          ? Colors.white
                          : const Color(0x7F0C0C0C),
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      side: BorderSide(
                        color: _canProceed
                            ? const Color(0xFF1EB74D)
                            : const Color(0xFFE4E5E6),
                        width: 1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _canProceed ? _onNext : null,
                    child: const Text(
                      'Далее',
                      style: TextStyle(
                        fontSize: 15,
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
      ),
    );
  }
}
