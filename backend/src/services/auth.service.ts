import { authRepository } from '../repositories/auth.repository';
import { usersRepository } from '../repositories/users.repository';
import { verifyCaptchaIfEnabled } from '../middleware/antibot.middleware';
import { AppError } from '../utils/appError';
import { signTokenPair, verifyRefreshToken } from '../utils/jwt';
import { formatRatingDisplay, normalizePhone } from '../utils/sanitize';

const HARDCODED_TEST_SMS_CODE = '111111';

export const authService = {
  async sendCode(params: {
    rawPhone: string;
    ipAddress: string;
    captchaToken?: string;
  }) {
    const phone = normalizePhone(params.rawPhone);

    // Architectural CAPTCHA hook (off when ENABLE_CAPTCHA=false)
    await verifyCaptchaIfEnabled(params.captchaToken, params.ipAddress);

    // Rate limit per TZ v1.1:
    // - max 5 requests per 10 min per IP
    // - max 3 requests per 10 min per phone number
    const [ipCount, phoneCount] = await Promise.all([
      authRepository.countSendCodeByIpLast10Min(params.ipAddress),
      authRepository.countSendCodeByPhoneLast10Min(phone),
    ]);

    if (ipCount >= 5) {
      throw new AppError(
        429,
        'TOO_MANY_REQUESTS_IP',
        'Слишком много запросов кода с вашего IP. Повторите через 10 минут.'
      );
    }

    if (phoneCount >= 3) {
      throw new AppError(
        429,
        'TOO_MANY_REQUESTS_PHONE',
        'Слишком много запросов кода на этот номер. Повторите через 10 минут.'
      );
    }

    await authRepository.logAttempt({
      phone,
      ipAddress: params.ipAddress,
      attemptType: 'send_code',
      success: true,
    });

    // Stub SMS provider: always succeeds without external SMS gateway
    return {
      phone,
      sent: true,
      test_mode: true,
      message: 'Код подтверждения отправлен (тестовый режим: используйте 111111)',
    };
  },

  async verifyCode(params: {
    rawPhone: string;
    code: string;
    ipAddress: string;
  }) {
    const phone = normalizePhone(params.rawPhone);

    // Anti brute-force per TZ v1.1: max 5 failed attempts in 15 min -> 429
    const failedAttempts = await authRepository.countFailedVerifyLast15Min(
      phone,
      params.ipAddress
    );
    if (failedAttempts >= 5) {
      throw new AppError(
        429,
        'VERIFY_LOCKED',
        'Превышено количество неудачных попыток ввода кода. Повторите через 15 минут.'
      );
    }

    const isValidCode = params.code.trim() === HARDCODED_TEST_SMS_CODE;

    await authRepository.logAttempt({
      phone,
      ipAddress: params.ipAddress,
      attemptType: 'verify_code',
      success: isValidCode,
    });

    if (!isValidCode) {
      throw new AppError(
        400,
        'INVALID_SMS_CODE',
        'Неверный код подтверждения'
      );
    }

    const { user, isNew } = await usersRepository.upsertByPhone(phone);

    if (user.status === 'blocked') {
      throw new AppError(
        403,
        'ACCOUNT_BLOCKED',
        'Ваш аккаунт заблокирован из-за нарушений условий использования'
      );
    }

    const tokens = signTokenPair({
      id: user.id,
      phone: user.phone,
      role: user.role,
    });

    const ratingInfo = formatRatingDisplay(
      Number(user.rating_avg),
      user.reviews_count
    );

    return {
      is_new_user: isNew,
      tokens: {
        access_token: tokens.accessToken,
        refresh_token: tokens.refreshToken,
        token_type: 'Bearer',
      },
      user: {
        id: user.id,
        phone: user.phone,
        full_name: user.full_name,
        avatar_url: user.avatar_url,
        city: user.city ?? null,
        role: user.role,
        status: user.status,
        car_model: user.car_model,
        car_plate: user.car_plate,
        car_color: user.car_color,
        ...ratingInfo,
      },
    };
  },

  async refreshTokens(refreshToken: string) {
    const payload = verifyRefreshToken(refreshToken);
    const user = await usersRepository.findById(payload.sub);
    if (!user) {
      throw new AppError(401, 'USER_NOT_FOUND', 'Пользователь не найден');
    }
    if (user.status === 'blocked') {
      throw new AppError(403, 'ACCOUNT_BLOCKED', 'Аккаунт заблокирован');
    }

    const tokens = signTokenPair({
      id: user.id,
      phone: user.phone,
      role: user.role,
    });

    return {
      access_token: tokens.accessToken,
      refresh_token: tokens.refreshToken,
      token_type: 'Bearer',
    };
  },
};
