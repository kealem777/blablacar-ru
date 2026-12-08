import { Router } from 'express';
import { z } from 'zod';

const router = Router();

export interface GeoSuggestionDto {
  place_id: string;
  title: string;
  subtitle: string;
  full_name: string;
  lat: number;
  lng: number;
}

const suggestQuerySchema = z.object({
  q: z.string().max(150).default(''),
  limit: z.coerce.number().int().min(1).max(15).default(7),
});

const reverseQuerySchema = z.object({
  lat: z.coerce.number().min(-90).max(90),
  lng: z.coerce.number().min(-180).max(180),
});

interface MapboxFeature {
  id?: string;
  text?: string;
  text_ru?: string;
  place_name?: string;
  place_name_ru?: string;
  center?: [number, number];
  relevance?: number;
}

interface NominatimItem {
  place_id?: number | string;
  display_name?: string;
  name?: string;
  lat?: string;
  lon?: string;
  address?: Record<string, string | undefined>;
}

async function fetchMapboxSuggest(
  q: string,
  limit: number
): Promise<GeoSuggestionDto[]> {
  const token = process.env.MAPBOX_PUBLIC_TOKEN;
  if (!token) return [];

  const url =
    `https://api.mapbox.com/geocoding/v5/mapbox.places/${encodeURIComponent(q)}.json` +
    `?access_token=${encodeURIComponent(token)}` +
    `&language=ru&country=ru&autocomplete=true&types=place,locality,neighborhood,address,poi&limit=${limit}`;

  const resp = await fetch(url, { signal: AbortSignal.timeout(5000) });
  if (!resp.ok) return [];
  const data = (await resp.json()) as { features?: MapboxFeature[] };
  const features = Array.isArray(data.features) ? data.features : [];

  const items: GeoSuggestionDto[] = [];
  for (const f of features) {
    if (typeof f.relevance === 'number' && f.relevance < 0.85) continue;
    if (!f.id || !Array.isArray(f.center) || f.center.length < 2) continue;
    const lng = Number(f.center[0]);
    const lat = Number(f.center[1]);
    if (!Number.isFinite(lat) || !Number.isFinite(lng)) continue;

    const fullName = (f.place_name_ru || f.place_name || f.text_ru || f.text || '').trim();
    const title = (f.text_ru || f.text || fullName).trim();
    if (!title) continue;

    let subtitle = fullName;
    if (fullName.toLowerCase().startsWith(title.toLowerCase())) {
      subtitle = fullName.slice(title.length).replace(/^,\s*/, '').trim();
    }

    items.push({
      place_id: `mapbox:${f.id}`,
      title,
      subtitle,
      full_name: fullName || title,
      lat,
      lng,
    });
  }
  return items;
}

async function fetchNominatimSuggest(
  q: string,
  limit: number
): Promise<GeoSuggestionDto[]> {
  const fetchLimit = Math.min(limit * 2, 15);
  const url =
    `https://nominatim.openstreetmap.org/search?format=jsonv2&accept-language=ru` +
    `&addressdetails=1&countrycodes=ru&limit=${fetchLimit}&q=${encodeURIComponent(q)}`;

  const resp = await fetch(url, {
    headers: { 'User-Agent': 'PutApp/1.0 (https://blablacar-ru.vercel.app)' },
    signal: AbortSignal.timeout(6000),
  });
  if (!resp.ok) throw new Error(`Nominatim HTTP ${resp.status}`);
  const rows = (await resp.json()) as NominatimItem[];
  if (!Array.isArray(rows)) return [];

  const items: GeoSuggestionDto[] = [];
  for (const row of rows) {
    const lat = Number(row.lat);
    const lng = Number(row.lon);
    if (!Number.isFinite(lat) || !Number.isFinite(lng) || !row.place_id) continue;

    const fullName = (row.display_name || row.name || '').trim();
    const parts = fullName
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean);
    const addr = row.address ?? {};
    const city = addr.city || addr.town || addr.village || addr.hamlet || '';
    const title =
      (row.name && row.name.trim()) ||
      (addr.road
        ? addr.house_number
          ? `${addr.road}, ${addr.house_number}`
          : addr.road
        : parts[0] || fullName);
    const subtitleParts = parts.filter((p) => p !== title).slice(0, 3);
    const subtitle = subtitleParts.length > 0 ? subtitleParts.join(', ') : city;

    items.push({
      place_id: `osm:${row.place_id}`,
      title,
      subtitle,
      full_name: city && !title.includes(city) ? `${title}, ${city}` : fullName || title,
      lat,
      lng,
    });
  }
  return items;
}

function deduplicatePlaces(list: GeoSuggestionDto[]): GeoSuggestionDto[] {
  const seen = new Set<string>();
  const out: GeoSuggestionDto[] = [];
  for (const item of list) {
    const key = `${item.title.toLowerCase()}|${item.lat.toFixed(2)}|${item.lng.toFixed(2)}`;
    if (seen.has(key)) continue;
    seen.add(key);
    out.push(item);
  }
  return out;
}

router.get('/suggest', async (req, res, next) => {
  try {
    const parsed = suggestQuerySchema.parse(req.query);
    const q = parsed.q.trim();
    if (q.length < 2) {
      res.status(200).json({ ok: true, data: { items: [] } });
      return;
    }

    let items: GeoSuggestionDto[] = [];
    let nominatimOk = false;
    try {
      items = await fetchNominatimSuggest(q, parsed.limit);
      nominatimOk = true;
    } catch {
      items = [];
    }

    if (!nominatimOk) {
      try {
        items = await fetchMapboxSuggest(q, parsed.limit);
      } catch {
        items = [];
      }
    }

    res.status(200).json({
      ok: true,
      data: { items: deduplicatePlaces(items).slice(0, parsed.limit) },
    });
  } catch (err) {
    next(err);
  }
});

router.get('/reverse', async (req, res, next) => {
  try {
    const { lat, lng } = reverseQuerySchema.parse(req.query);

    try {
      const url =
        `https://nominatim.openstreetmap.org/reverse?format=jsonv2&accept-language=ru&lat=${lat}&lon=${lng}`;
      const resp = await fetch(url, {
        headers: { 'User-Agent': 'PutApp/1.0 (https://blablacar-ru.vercel.app)' },
        signal: AbortSignal.timeout(6000),
      });
      if (resp.ok) {
        const item = (await resp.json()) as NominatimItem;
        if (item?.place_id) {
          const fullName = (item.display_name || item.name || '').trim();
          const addr = item.address ?? {};
          const title =
            (addr.city || addr.town || addr.village || addr.road || item.name || fullName).trim();
          const subtitle = fullName
            .split(',')
            .map((s) => s.trim())
            .filter((s) => s && s !== title)
            .slice(0, 3)
            .join(', ');
          res.status(200).json({
            ok: true,
            data: {
              place_id: `osm:${item.place_id}`,
              title,
              subtitle,
              full_name: fullName || title,
              lat,
              lng,
            },
          });
          return;
        }
      }
    } catch {
      // fallback to Mapbox below
    }

    const token = process.env.MAPBOX_PUBLIC_TOKEN;
    if (token) {
      try {
        const url =
          `https://api.mapbox.com/geocoding/v5/mapbox.places/${lng},${lat}.json` +
          `?access_token=${encodeURIComponent(token)}&language=ru&limit=1`;
        const resp = await fetch(url, { signal: AbortSignal.timeout(5000) });
        if (resp.ok) {
          const data = (await resp.json()) as { features?: MapboxFeature[] };
          const f = data.features?.[0];
          if (f?.id) {
            const fullName = (f.place_name_ru || f.place_name || f.text_ru || f.text || '').trim();
            const title = (f.text_ru || f.text || fullName).trim();
            const subtitle = fullName.toLowerCase().startsWith(title.toLowerCase())
              ? fullName.slice(title.length).replace(/^,\s*/, '').trim()
              : fullName;
            res.status(200).json({
              ok: true,
              data: {
                place_id: `mapbox:${f.id}`,
                title,
                subtitle,
                full_name: fullName || title,
                lat,
                lng,
              },
            });
            return;
          }
        }
      } catch {
        // handled below
      }
    }

    res.status(404).json({
      ok: false,
      error: { code: 'GEO_NOT_FOUND', message: 'Не удалось определить адрес по координатам' },
    });
  } catch (err) {
    next(err);
  }
});

export default router;
