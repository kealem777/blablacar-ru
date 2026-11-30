# Project Architecture: БЛАБЛАКАР.РУ

## 1. System Overview
Mobile carpooling / minibus booking service for Russian rural and suburban areas ("из села в село").
- **Frontend (Mobile & Admin)**: Flutter (Android APK + Web/Desktop ready, responsive).
- **Backend & Database**:
  - **Database & Storage & Realtime**: Supabase (PostgreSQL with RLS, Realtime Chat, Storage for car/user photos).
  - **API Server**: Fastify / Node.js lightweight API or direct Supabase client SDK (instant response, zero server lag, completely free tier hosted).
  - **Admin Panel**: Built into Flutter app (Admin mode with role switcher or separate route) + web support.

## 2. Requirements Mapping
1. **Onboarding**: Multi-step intro, guest catalog browsing or quick registration.
2. **Auth**: Phone-based with mock SMS code `111111`, user profile setup (name, photo, gender, birth date, smoking preference).
3. **Catalog & Routes**:
   - Filter by city / region.
   - Route details with map overview & subscribed drivers counter.
   - Suggest custom route (sent to admin).
4. **Driver Flow**:
   - Driver profile (car model, color, license plate, car photos).
   - Subscribe to route (pickup point, dropoff point, price, departure days & schedule).
   - Manage passenger requests (accept/reject, view passenger info & rating: "5 звезд, нет отзывов").
5. **Passenger Flow**:
   - Search rides by date & route.
   - Driver card (map, departure time, price, car info; phone/chat locked before payment).
   - Book seat -> 10-minute timer for driver confirmation -> "Pay commission" (instant mock card payment) -> unlocked driver contact & in-app chat.
   - My rides (active, archive, repeat booking without repaying commission).
6. **Chat**:
   - Real-time messages, image attachments, mock push notifications.
7. **Reviews**:
   - Rating 1-5 + text review after ride completion.
   - Default when empty: "5 звезд, нет отзывов".
8. **Admin Panel**:
   - Staff management (roles, block/unblock, registration requests).
   - Route management (add, edit, publish/archive, map coordinates).
   - User route suggestions review.

## 3. Database Schema (PostgreSQL / Supabase)
- `users`: id, phone, full_name, avatar_url, gender, birth_date, is_smoker, role ('user', 'driver', 'admin', 'moderator'), created_at.
- `driver_profiles`: id, user_id, car_make_model, car_color, license_plate, car_photos (text[]).
- `routes`: id, title, description, origin_name, origin_lat, origin_lng, destination_name, destination_lat, destination_lng, is_published, created_at.
- `route_subscriptions` (driver schedules): id, route_id, driver_id, days_of_week, departure_time, pickup_point, dropoff_point, price, is_active.
- `bookings`: id, route_subscription_id, passenger_id, status ('pending', 'accepted_unpaid', 'paid_confirmed', 'rejected', 'cancelled', 'completed'), requested_date, price, is_commission_paid, created_at, expires_at.
- `chat_messages`: id, booking_id, sender_id, text, image_url, created_at.
- `reviews`: id, booking_id, author_id, target_user_id, rating (1-5), comment, created_at.
- `route_suggestions`: id, user_id, description, status ('pending', 'approved', 'rejected'), created_at.
- `staff_requests`: id, user_id, full_name, email, role, status ('pending', 'approved', 'rejected'), permissions.
