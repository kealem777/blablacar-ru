import { Router } from 'express';
import { z } from 'zod';
import { authService } from '../services/auth.service';
import { antiBotGuard } from '../middleware/antibot.middleware';
import { getClientIp } from '../middleware/rateLimit.middleware';

const router = Router();

const sendCodeSchema = z.object({
  phone: z.string().min(10).max(25),
  captcha_token: z.string().optional(),
  website: z.string().optional(),
  _hp: z.string().optional(),
  honeypot: z.string().optional(),
});

const verifyCodeSchema = z.object({
  phone: z.string().min(10).max(25),
  code: z.string().min(4).max(10),
  website: z.string().optional(),
  _hp: z.string().optional(),
  honeypot: z.string().optional(),
});

const refreshSchema = z.object({
  refresh_token: z.string().min(10),
});

router.post('/send-code', antiBotGuard, async (req, res, next) => {
  try {
    const body = sendCodeSchema.parse(req.body);
    const result = await authService.sendCode({
      rawPhone: body.phone,
      ipAddress: getClientIp(req),
      captchaToken: body.captcha_token,
    });
    res.status(200).json({ ok: true, data: result });
  } catch (err) {
    next(err);
  }
});

router.post('/verify-code', antiBotGuard, async (req, res, next) => {
  try {
    const body = verifyCodeSchema.parse(req.body);
    const result = await authService.verifyCode({
      rawPhone: body.phone,
      code: body.code,
      ipAddress: getClientIp(req),
    });
    res.status(200).json({ ok: true, data: result });
  } catch (err) {
    next(err);
  }
});

router.post('/refresh', async (req, res, next) => {
  try {
    const body = refreshSchema.parse(req.body);
    const tokens = await authService.refreshTokens(body.refresh_token);
    res.status(200).json({ ok: true, data: tokens });
  } catch (err) {
    next(err);
  }
});

export default router;
