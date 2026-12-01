import 'package:flutter/material.dart';

enum AppUserRole {
  driver('Водитель'),
  passenger('Пассажир');

  final String label;
  const AppUserRole(this.label);
}

/// Screen: "Выберите роль" (Switch between Водитель / Пассажир in Profile)
class ProfileRoleSelectionScreen extends StatefulWidget {
  final AppUserRole initialRole;
  final ValueChanged<AppUserRole>? onRoleChanged;

  const ProfileRoleSelectionScreen({
    super.key,
    this.initialRole = AppUserRole.driver,
    this.onRoleChanged,
  });

  @override
  State<ProfileRoleSelectionScreen> createState() =>
      _ProfileRoleSelectionScreenState();
}

class _ProfileRoleSelectionScreenState
    extends State<ProfileRoleSelectionScreen> {
  late AppUserRole _selectedRole;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
  }

  void _selectRole(AppUserRole role) {
    if (_selectedRole == role) return;
    setState(() => _selectedRole = role);
    widget.onRoleChanged?.call(role);
  }

  @override
  Widget build(BuildContext context) {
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
                    onTap: () => Navigator.of(context).pop(_selectedRole),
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
                      'Выберите роль',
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

            // Role radio list
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRoleRow(AppUserRole.driver),
                  const SizedBox(height: 24),
                  _buildRoleRow(AppUserRole.passenger),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleRow(AppUserRole role) {
    final isSelected = _selectedRole == role;
    return GestureDetector(
      onTap: () => _selectRole(role),
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF1EB74D),
                width: 2,
              ),
            ),
            alignment: Alignment.center,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              width: isSelected ? 12 : 0,
              height: isSelected ? 12 : 0,
              decoration: const BoxDecoration(
                color: Color(0xFF1EB74D),
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            role.label,
            style: const TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 15,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w600,
              height: 1.33,
            ),
          ),
        ],
      ),
    );
  }
}
