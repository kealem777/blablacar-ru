import { query } from '../db/pool';

export const authRepository = {
  async logAttempt(params: {
    phone: string;
    ipAddress: string;
    attemptType: 'send_code' | 'verify_code';
    success: boolean;
  }): Promise<void> {
    await query(
      `INSERT INTO auth_attempts (phone, ip_address, attempt_type, success)
       VALUES ($1, $2, $3, $4)`,
      [params.phone, params.ipAddress, params.attemptType, params.success]
    );
  },

  async countSendCodeByIpLast10Min(ipAddress: string): Promise<number> {
    const { rows } = await query<{ cnt: string }>(
      `SELECT COUNT(*)::text AS cnt
       FROM auth_attempts
       WHERE ip_address = $1
         AND attempt_type = 'send_code'
         AND created_at >= now() - interval '10 minutes'`,
      [ipAddress]
    );
    return Number(rows[0]?.cnt ?? 0);
  },

  async countSendCodeByPhoneLast10Min(phone: string): Promise<number> {
    const { rows } = await query<{ cnt: string }>(
      `SELECT COUNT(*)::text AS cnt
       FROM auth_attempts
       WHERE phone = $1
         AND attempt_type = 'send_code'
         AND created_at >= now() - interval '10 minutes'`,
      [phone]
    );
    return Number(rows[0]?.cnt ?? 0);
  },

  async countFailedVerifyLast15Min(
    phone: string,
    ipAddress: string
  ): Promise<number> {
    const { rows } = await query<{ cnt: string }>(
      `SELECT COUNT(*)::text AS cnt
       FROM auth_attempts
       WHERE (phone = $1 OR ip_address = $2)
         AND attempt_type = 'verify_code'
         AND success = false
         AND created_at >= now() - interval '15 minutes'`,
      [phone, ipAddress]
    );
    return Number(rows[0]?.cnt ?? 0);
  },
};
