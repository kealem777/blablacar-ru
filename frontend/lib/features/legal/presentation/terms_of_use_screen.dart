import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TermsOfUseScreen extends StatelessWidget {
  final bool showAcceptButton;
  final VoidCallback? onAccept;

  const TermsOfUseScreen({
    super.key,
    this.showAcceptButton = false,
    this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF1F2F3),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F2F3),
        body: SafeArea(
          child: Column(
            children: [
              // Header matching Figma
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
                    // Round back button with green icon
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F7F8),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: Color(0xFF1EB74D),
                          ),
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Условия использования',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48), // Balances the back button
                  ],
                ),
              ),

              // Scrollable Legal Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Условия использования приложения «Путь»\nДата последнего обновления: 26.02.2026',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          height: 1.33,
                        ),
                      ),
                      const SizedBox(height: 20),

                      _buildSection(
                        title: '1. Введение',
                        body:
                            '1.1. Настоящие условия использования (далее – «Условия») регулируют отношения между Компанией «Путь» (далее – «Компания») и пользователем (далее – «Пользователь») мобильного приложения (далее – «Приложение»).\n\n1.2. Используя приложение, Пользователь соглашается с настоящими условиями.',
                      ),

                      _buildSection(
                        title: '2. Предмет условий',
                        body:
                            '2.1. Приложение предоставляет Пользователю возможность находить попутчиков, отправлять посылки, просматривать маршруты и договариваться о поездках на взаимовыгодных условиях.',
                      ),

                      _buildSection(
                        title: '3. Регистрация и доступ к приложению',
                        body:
                            '3.1. Для использования функций приложения требуется авторизация по номеру телефона.\n\n3.2. Пользователь несёт ответственность за достоверность указанных данных и безопасность доступа к своему аккаунту.',
                      ),

                      _buildSection(
                        title: '4. Права и обязанности Пользователя',
                        body:
                            '4.1. Пользователь имеет право использовать приложение в соответствии с настоящими условиями.\n\n4.2. Пользователь обязуется соблюдать правила безопасности в поездках и не использовать приложение в незаконных целях.',
                      ),

                      _buildSection(
                        title: '5. Права и обязанности Компании',
                        body:
                            '5.1. Компания имеет право улучшать и изменять функционал приложения.\n\n5.2. Компания обязуется обеспечивать конфиденциальность и безопасность персональных данных Пользователя.',
                      ),

                      _buildSection(
                        title: '6. Ответственность',
                        body:
                            '6.1. Сервис является информационным посредником между водителями и пассажирами. Водители и пассажиры несут персональную ответственность за соблюдение ПДД и договоренностей.',
                      ),

                      _buildSection(
                        title: '7. Интеллектуальная собственность',
                        body:
                            '7.1. Все права на мобильное приложение «Путь», графические элементы и программный код защищены законодательством.',
                      ),

                      _buildSection(
                        title: '8. Изменение условий',
                        body:
                            '8.1. Компания имеет право изменять настоящие условия с уведомлением пользователей в приложении.',
                      ),

                      _buildSection(
                        title: '9. Применимое право',
                        body:
                            '9.1. К настоящим условиям применяется действующее законодательство Российской Федерации.',
                      ),

                      _buildSection(
                        title: '10. Контактная информация',
                        body:
                            'Служба поддержки сервиса «Путь»: support@put-app.ru\nТелефон горячей линии: 8 (800) 200-45-10',
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              if (showAcceptButton)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F2F3),
                    border: Border(
                      top: BorderSide(color: Color(0xFFE4E5E6), width: 1),
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: onAccept ?? () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1EB74D),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Далее',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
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

  Widget _buildSection({required String title, required String body}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.33,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 15,
              fontWeight: FontWeight.w400,
              height: 1.33,
            ),
          ),
        ],
      ),
    );
  }
}
