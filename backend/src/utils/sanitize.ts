import { AppError } from './appError';

/**
 * Normalizes Russian & international phone numbers to E.164 format (+7XXXXXXXXXX).
 */
export function normalizePhone(raw: string): string {
  const digits = raw.replace(/\D/g, '');
  if (digits.length === 11 && digits.startsWith('8')) {
    return `+7${digits.slice(1)}`;
  }
  if (digits.length === 11 && digits.startsWith('7')) {
    return `+${digits}`;
  }
  if (digits.length === 10 && digits.startsWith('9')) {
    return `+7${digits}`;
  }
  if (digits.length >= 10 && digits.length <= 15) {
    return `+${digits}`;
  }
  throw new AppError(
    400,
    'INVALID_PHONE',
    'Некорректный формат номера телефона (ожидается +7XXXXXXXXXX)'
  );
}

/**
 * Strips HTML tags & control characters to protect against XSS / injection in text fields.
 */
export function sanitizeText(value: string | null | undefined, maxLen = 250): string | null {
  if (value === null || value === undefined) return null;
  const cleaned = value
    .replace(/<[^>]*>/g, '')
    .replace(/[\u0000-\u001F\u007F]/g, '')
    .trim();
  return cleaned.length > maxLen ? cleaned.slice(0, maxLen) : cleaned;
}

/**
 * Formats rating display strictly per TZ v1.1:
 * - reviews_count == 0 -> "5 звезд, нет отзывов"
 * - reviews_count > 0  -> "<avg> (<count> отзывов)"
 */
export function formatRatingDisplay(ratingAvg: number, reviewsCount: number): {
  rating_avg: number;
  reviews_count: number;
  rating_display: string;
} {
  if (!reviewsCount || reviewsCount <= 0) {
    return {
      rating_avg: 5.0,
      reviews_count: 0,
      rating_display: '5 звезд, нет отзывов',
    };
  }
  const avg = Number(Number(ratingAvg).toFixed(1));
  return {
    rating_avg: avg,
    reviews_count: reviewsCount,
    rating_display: `${avg.toFixed(1)} (${reviewsCount})`,
  };
}
