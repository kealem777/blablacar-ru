import 'package:flutter/material.dart';

/// Screen: "Личные данные" (Edit user name, photo & phone number)
class ProfilePersonalDataScreen extends StatefulWidget {
  final String initialName;
  final String initialPhone;
  final String? avatarUrl;
  final void Function(String name, String phone)? onSaved;

  const ProfilePersonalDataScreen({
    super.key,
    this.initialName = 'Анастасия',
    this.initialPhone = '+7 900 123 45 67',
    this.avatarUrl,
    this.onSaved,
  });

  @override
  State<ProfilePersonalDataScreen> createState() =>
      _ProfilePersonalDataScreenState();
}

class _ProfilePersonalDataScreenState extends State<ProfilePersonalDataScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  bool _photoChanged = false;

  bool get _hasChanges =>
      _photoChanged ||
      _nameController.text.trim() != widget.initialName ||
      _phoneController.text.trim() != widget.initialPhone;

  bool get _canSave =>
      _hasChanges &&
      _nameController.text.trim().isNotEmpty &&
      _phoneController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName)
      ..addListener(() => setState(() {}));
    _phoneController = TextEditingController(text: widget.initialPhone)
      ..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _onEditAvatarTap() {
    setState(() => _photoChanged = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Выбор фото профиля'),
        backgroundColor: Color(0xFF1EB74D),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _save() {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    widget.onSaved?.call(name, phone);
    Navigator.of(context).pop({'name': name, 'phone': phone});
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F3),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE4E5E6), width: 1),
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
                        size: 26,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Личные данные',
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
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF7F7F8),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.more_horiz_rounded,
                      color: Color(0xFF0C0C0C),
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                child: Column(
                  children: [
                    // Avatar with green edit badge
                    GestureDetector(
                      onTap: _onEditAvatarTap,
                      child: SizedBox(
                        width: 96,
                        height: 96,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE4E5E6),
                                shape: BoxShape.circle,
                                image: widget.avatarUrl != null
                                    ? DecorationImage(
                                        image: NetworkImage(widget.avatarUrl!),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: widget.avatarUrl == null
                                  ? const Icon(
                                      Icons.person_rounded,
                                      size: 48,
                                      color: Color(0xFF61636B),
                                    )
                                  : null,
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
                                child: const Icon(
                                  Icons.edit_rounded,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Имя
                    _buildUnderlineField(
                      label: 'Имя',
                      controller: _nameController,
                      keyboardType: TextInputType.name,
                    ),
                    const SizedBox(height: 8),

                    // Номер телефона
                    _buildUnderlineField(
                      label: 'Номер телефона',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      suffixIcon: const Icon(
                        Icons.phone_rounded,
                        size: 18,
                        color: Color(0xFF61636B),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Sticky bottom Save bar
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottomInset),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F3),
                border: Border(
                  top: BorderSide(color: Color(0xFFE4E5E6), width: 1),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: _canSave
                    ? ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1EB74D),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Сохранить',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w600,
                            height: 1.33,
                          ),
                        ),
                      )
                    : OutlinedButton(
                        onPressed: null,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: Color(0xFFE4E5E6),
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Сохранить',
                          style: TextStyle(
                            color: Color(0x7F0C0C0C),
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

  Widget _buildUnderlineField({
    required String label,
    required TextEditingController controller,
    required TextInputType keyboardType,
    Widget? suffixIcon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE4E5E6), width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0x7F0C0C0C),
                    fontSize: 12,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                  ),
                ),
                TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  cursorColor: const Color(0xFF0C0C0C),
                  style: const TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.only(top: 2, bottom: 2),
                  ),
                ),
              ],
            ),
          ),
          if (suffixIcon != null) ...[
            const SizedBox(width: 8),
            suffixIcon,
          ],
        ],
      ),
    );
  }
}
