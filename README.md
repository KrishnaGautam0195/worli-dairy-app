# Worli Dairy

One unified Flutter project supporting three roles across mobile and web:

1. **Consumer (Android/Mobile App)** — Browse dairy products, manage subscriptions, track daily orders & deliveries, view wallet balances/recharges/statements, explore offers & delivery streaks, and manage profile & bottle returns.
2. **Rider (Android/Mobile App)** — Execute morning delivery routes (`Today's Route`), open external map directions, mark delivery outcomes (`Delivered` / `Not Delivered` + mandatory reasons + 7:00 AM lockout demo), attach Proof of Delivery, inspect Load Summary & Delivery History, and review Offline & Pending Sync status.
3. **Admin (Responsive Web Console)** — Desktop-first (also responsive on Tablet and Mobile browsers) operations dashboard with sidebar navigation, KPI metrics, delivery overview, tomorrow demand preview, quick actions, recent activity, and module entry points.

---

## Current Status: Static UI & Architecture Phase

### Implemented (Static UI Only)
- Splash, Role Selection, and Mock OTP Authentication (`Consumer` & `Rider`)
- Consumer App Modules 1–7 (Dashboard, Products, Subscriptions, Deliveries, Wallet, Offers & Rewards, Profile & Support)
- Rider App Modules 1–8 (Dashboard, Today's Route, Delivery History, Load Summary, Profile, Stop Details + External Map Launch, Delivery Actions, Proof of Delivery, Offline & Sync Status)
- Application-level Web/Android platform-aware routing (`WorliDairyApp` + `AppRouter`)
- Admin Web Login (mock auth), Admin Layout (`AdminSidebar`, `AdminHeader`, `AdminLayout`), Admin Dashboard Module 1, and route-backed placeholder screens for Products, Customers, Demand, Riders & Routes, Deliveries, Offers, Settings, Reports & Analytics, Complaints & Exports, and Not Found handling

### Planned (Future Backend Integration — Not Yet Implemented)
- Real Supabase / REST backend persistence, database queries, and storage
- Real authentication, OTP SMS delivery, and server-verified Admin role authorization
- Real payment gateway / Razorpay wallet recharges and invoice deductions
- Server-side demand calculations, 7:00 AM IST route lockouts, and push notifications
- Live rider GPS tracking and background offline synchronization queue

---

## Project Structure

```text
lib/
├── app/
│   ├── app.dart                  # Shared WorliDairyApp root widget
│   └── app_router.dart           # Platform-aware routing, guards, unknown route
├── core/
│   ├── base_view/                # Shared BaseView scaffold wrapper
│   ├── constants/                # Worli Dairy theme colors (AppColors)
│   ├── routes/                   # AppRoutes constants & AppPages bridge
│   ├── services/                 # SharedPrefService & network/notification stubs
│   ├── theme/                    # ThemeData (default Flutter typography)
│   ├── utils/                    # Font sizes, styles, platform HTTP/URL helpers
│   └── widgets/                  # Shared AppButton, BaseText, AppShimmer, etc.
└── features/
    ├── splash/                   # Android mobile splash screen
    ├── role_selection/           # Consumer / Rider role selection (`/app`)
    ├── authentication/           # Consumer & Rider mock OTP auth
    ├── consumer/                 # Completed Consumer static modules
    ├── rider/                    # Completed Rider static modules
    └── admin/
        ├── authentication/       # AdminLoginScreen, controller, binding, AdminMockAuthService
        ├── admin_navigation/     # AdminLayout, AdminSidebar, AdminHeader
        ├── models/               # Dashboard KPI, demand, rider, activity & nav models
        └── presentation/
            ├── dashboard/        # Admin Dashboard Module 1
            ├── products/         # /admin/products placeholder
            ├── customers/        # /admin/customers placeholder
            ├── demand/           # /admin/demand placeholder
            ├── riders/           # /admin/riders placeholder
            ├── deliveries/       # /admin/deliveries placeholder
            ├── offers/           # /admin/offers placeholder
            ├── settings/         # /admin/settings placeholder
            ├── reports/          # /admin/reports placeholder (optional analytics)
            ├── complaints/       # /admin/complaints placeholder (optional operations)
            ├── not_found/        # Safe 404 fallback page
            └── widgets/          # Dashboard cards & shared placeholder scaffold
```

---

## Web vs Android Entry Behavior

- **Flutter Web (Chrome / Cloudflare Pages)**:
  - Uses path-based URLs via `usePathUrlStrategy()`.
  - Opening `/` or `/admin` opens **`AdminLoginScreen`** directly (no mobile Splash or Consumer/Rider Role Selection).
  - Unauthenticated access to `/admin/dashboard` or any `/admin/*` sub-route redirects to `/admin`.
  - Opening `/app` opens the existing **`RoleSelectionScreen`** for Consumer/Rider previewing.
- **Android / Mobile**:
  - Starts on `AppRoutes.splash` (`/splash`), runs the existing Splash flow, and transitions automatically to **`RoleSelectionScreen`** (`/app`).
  - Consumer and Rider authentication, role guards, and navigation remain completely intact.

---

## Route Table

| Route | Expected Screen | Access / Notes |
|---|---|---|
| `/` | `AdminLoginScreen` (Web) / `Splash` (Android) | Platform-aware root |
| `/admin` | `AdminLoginScreen` | Web Admin entry |
| `/admin/dashboard` | `AdminDashboardScreen` | Protected by mock Admin guard |
| `/admin/products` | `AdminProductsScreen` | Protected placeholder inside AdminLayout |
| `/admin/customers` | `AdminCustomersScreen` | Protected placeholder inside AdminLayout |
| `/admin/demand` | `AdminDemandScreen` | Protected placeholder inside AdminLayout |
| `/admin/riders` | `AdminRidersScreen` | Protected placeholder inside AdminLayout |
| `/admin/deliveries` | `AdminDeliveriesScreen` | Protected placeholder inside AdminLayout |
| `/admin/offers` | `AdminOffersScreen` | Protected placeholder inside AdminLayout |
| `/admin/settings` | `AdminSettingsScreen` | Protected placeholder inside AdminLayout |
| `/admin/reports` | `AdminReportsScreen` | Optional analytics placeholder |
| `/admin/complaints` | `AdminComplaintsScreen` | Optional complaints/exports placeholder |
| `/app` | `RoleSelectionScreen` | Existing Consumer / Rider entry |
| `/splash` | `Splash` | Mobile splash route |
| Any unknown path | `AdminNotFoundScreen` | Safe fallback with return link |

---

## Mock Authentication Credentials (Static UI Only)

### Admin Web Console
- **Email**: `admin@worlidairy.com`
- **Password**: `Admin@123`
- *(A "Fill Demo" button is available on `AdminLoginScreen` for quick testing.)*

### Consumer & Rider Mobile Preview
- **Phone Number**: Any valid 10-digit Indian mobile number starting with `6`, `7`, `8`, or `9` (e.g., `9876543210`).
- **Mock OTP**: `123456`

> **Important Security Notice**: Client-side mock credentials and route guards are strictly for static UI demonstration. In production, a backend server must authenticate users, issue verifiable session tokens, and enforce Admin role authorization server-side before returning protected data or accepting mutations.

---

## Local Development Commands

```bash
# Install packages
flutter pub get

# Run static analysis
flutter analyze

# Run tests
flutter test

# Run Admin Web Console in Chrome
flutter run -d chrome

# (Optional) Run explicit Admin Web entrypoint in Chrome
flutter run -d chrome -t lib/main_admin.dart

# Run mobile app on connected Android device/emulator
flutter run
```

---

## Web Release Build & Free Hosting (Cloudflare Pages)

Deploy the Admin Web application for free using **Cloudflare Pages Direct Upload** (`https://<available-project-name>.pages.dev`) without buying a custom domain.

### 1. Build the Web Release Output

Run from the project root:

```bash
flutter build web --release
```

Verify that `build/web/index.html` exists and that there is **no** `build/web/404.html` file (Cloudflare Pages automatically serves `index.html` for all client-side SPA routes such as `/admin/dashboard` when no top-level `404.html` is present).

### 2. Deploy via Cloudflare Pages (Direct Upload)

1. Go to [Cloudflare](https://dash.cloudflare.com/sign-up) and create a free account (or sign in).
2. In the left navigation, open **Workers & Pages** → **Create** → **Pages** tab.
3. Choose **Upload assets** (Direct Upload) under creating a project.
4. Enter an available project name (for example `worli-dairy-admin`) to claim your free `https://<available-project-name>.pages.dev` URL, and click **Create project**.
5. Drag and drop or select the entire generated **`build/web`** folder (not the outer `build` folder), wait for upload completion, and click **Deploy site**.
6. Cloudflare Pages assigns your live URL: `https://<available-project-name>.pages.dev`.
7. Test the hosted deployment:
   - Open `https://<available-project-name>.pages.dev/` → loads **Admin Login** directly.
   - Sign in with demo credentials → navigates to `/admin/dashboard`.
   - Navigate to `/admin/products` or `/admin/demand` and press **Refresh (F5)** → Cloudflare Pages serves `index.html` (SPA fallback) and Flutter restores the requested route cleanly.
8. **Deploying Future Updates**:
   - Re-run `flutter build web --release` locally.
   - Open your project in **Cloudflare Dashboard → Workers & Pages → \<your project\> → Create new deployment**, upload the updated `build/web` directory, and click **Save and Deploy**.
