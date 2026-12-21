# 🐾 Rafiq - Smart Pet Care Platform

Rafiq is a smart pet care app that connects pet owners, their pets, and veterinary services. It combines a smart collar (heart rate, temperature, location) with AI-based health insights, clinic booking, a pet store, and a community with chat.

## 🌟 Key Features

### 🔐 Authentication & Account Management
* **Secure Auth:** Registration, login, and OTP-based password recovery.
* **Role-Based Onboarding:** Separate sign-up journeys for Pet Owners and Veterinarians (vets upload their documents for verification).
* **Personalized Setup:** Interest selection that shapes the community experience.
* **Account Management:** Edit name, email and phone, change password, and delete the account.

### ⚙️ User Experience & Privacy
* **Localization & Theming:** English/Arabic (RTL) and Dark/Light modes.
* **Privacy Controls:** Settings synced with the server to manage profile visibility, pet visibility, phone number visibility, and who can send chat messages.
* **Responsive UI:** Phones and tablets, portrait orientation.

### 🏥 Clinics & Appointment Management
* **Clinic Directory:** Search vet clinics, view detailed profiles, ratings, and reviews.
* **Booking System:** Book appointments from the clinic's available time slots, with a visit reason and notes.
* **Appointment Lifecycle:** Pending, Confirmed, Completed, and Cancelled, with approve/reject/complete actions for the clinic owner and conflict checks when scheduling.
* **Clinic Management:** Vets can add and edit their clinics.

### 🧠 Smart Collar & Health Monitoring
* **Near Real-time Vitals:** Heart rate and temperature, refreshed by polling the backend every 3 seconds, plus the pet's location on a map.
* **AI Diagnosis:** A health assessment computed by the backend's ML model from the collar readings.
* **Collar Links:** Link a collar to a pet from the app. *Linking is stored on the device only (see Known Limitations).*
* **Pet Profiles:** Pet details, medical records, and upcoming appointments.

### 💬 Community & Chat
* **Community Feed:** Posts with photos/videos, categories, likes, and comments, with background upload and retry.
* **Public Profiles:** Follow/unfollow users and browse their posts, pets, and clinics.
* **Real-time Chat:** One-to-one chat with online status and typing indicators, built on SignalR.

### 🛒 Pet Store & Admin Operations
* **Marketplace:** Browse, search, and buy pet essentials, with a cart and checkout.
* **Admin Inventory:** Admins add, edit, and delete products.
* **Order Processing:** Order history and admin actions (accept / cancel).

---

## 📸 UI Showcase

### 🔐 Authentication & Onboarding
| Login | Registration | Role Selection | Interest Selection | Auth/OTP |
| :---: | :---: | :---: | :---: | :---: |
| <img src="snapshots/auth/auth-login.png" width="150"> | <img src="snapshots/auth/auth-signup-step1.png" width="150"> | <img src="snapshots/auth/auth-role-selection.png" width="150"> | <img src="snapshots/auth/auth-interests.png" width="150"> | <img src="snapshots/auth/auth-otp-verification.png" width="150"> |

### ⚙️ Settings
| Settings (Light/EN) | Settings (Dark/AR) | Privacy & Security |
| :---: | :---: | :---: |
| <img src="snapshots/profile_settings/settings-main-en-light.png" width="150"> | <img src="snapshots/profile_settings/settings-main-ar-dark.png" width="150"> | <img src="snapshots/profile_settings/settings-privacy-security.png" width="150"> |

### 👤 Profiles
| Doctor Profile | Owner Profile | Pet Profile |
| :---: | :---: | :---: |
| <img src="snapshots/profile_settings/profile-doctor.png" width="150"> | <img src="snapshots/profile_settings/profile-owner.png" width="150"> | <img src="snapshots/profile_settings/profile-pet-details.png" width="150"> |

### 🏠 Home Dashboard
| Dashboard (Connected) | Dashboard (Not Connected) | Dashboard (Dark) | Health Records |
| :---: | :---: | :---: | :---: |
| <img src="snapshots/home_collar/home-dashboard.png" width="150"> | <img src="snapshots/home_collar/no-collar.png" width="150"> | <img src="snapshots/home_collar/home-dashboard-dark.png" width="150"> | <img src="snapshots/home_collar/home-dashboard-records.png" width="150"> |

### 🐾 Smart Collar
| Collar Vitals | AI Diagnosis | Linked Collar | Link Collar |
| :---: | :---: | :---: | :---: |
| <img src="snapshots/home_collar/collar-vitals-map.png" width="150"> | <img src="snapshots/home_collar/collar-ai-diagnosis.png" width="150"> | <img src="snapshots/home_collar/collar-connected.png" width="150"> | <img src="snapshots/home_collar/collar-link-device.png" width="150"> |

### 🏥 Clinics & Appointment Booking
| Clinic Directory | Clinic Profile | Book Appointment | Manage Appointments |
| :---: | :---: | :---: | :---: |
| <img src="snapshots/clinics_appointments/clinic-directory.png" width="150"> | <img src="snapshots/clinics_appointments/clinic-profile.png" width="150"> | <img src="snapshots/clinics_appointments/appointment-book-clinic.png" width="150"> | <img src="snapshots/clinics_appointments/appointment-manage-confirmed.png" width="150"> |

### 💬 Community & Chat
| Community Feed | Add Post | Post Comments | Chat Interface |
| :---: | :---: | :---: | :---: |
| <img src="snapshots/community_chat/community-feed.png" width="150"> | <img src="snapshots/community_chat/community-add-post.png" width="150"> | <img src="snapshots/community_chat/community-post-comments.png" width="150"> | <img src="snapshots/community_chat/chat-conversation.png" width="150"> |

### 🛒 Pet Store & Management
| Store Browse | Shopping Cart | Admin: Order Management | Admin: Product Form |
| :---: | :---: | :---: | :---: |
| <img src="snapshots/store/store-products.png" width="150"> | <img src="snapshots/store/store-cart.png" width="150"> | <img src="snapshots/store/store-admin-orders.png" width="150"> | <img src="snapshots/store/store-admin-product-form.png" width="150"> |

---

## 🏗 Architecture

The app follows a **feature-first Clean Architecture**. Each feature has three layers:

```
lib/
├── app/                  # App shell: MaterialApp, routes, app-wide Cubits, keys
├── core/                 # Shared code: DI, network (Dio), error handling, theme,
│                         # constants, helpers, reusable widgets, storage
├── features/
│   ├── auth/  chat/  clinics/  collar/  community/
│   ├── pets/  profile/  settings/  store/  onboarding/  home/
│   └── <feature>/
│       ├── data/         # datasources, models (extend entities, handle JSON),
│       │                 # repository implementations
│       ├── domain/       # entities, repository contracts, use cases
│       └── presentation/ # cubits, pages, widgets
├── l10n/                 # English / Arabic localization
└── layout/               # Main layout with the bottom navigation
```

* State is managed with **Cubit** only. The repository contract lives in `domain` and its implementation in `data`.
* Repositories throw typed `Failure`s, which are mapped to localized messages in one place.
* Use cases are used only for real business logic (for example, appointment conflict checks).

## 🛠 Tech Stack

* **Framework:** Flutter (mobile and tablet)
* **State Management:** Cubit (`flutter_bloc`)
* **Dependency Injection:** `get_it`
* **Networking:** Dio with an auth interceptor
* **Real-time:** SignalR (`signalr_netcore`) for chat
* **Maps & Location:** `flutter_map`, `latlong2`, `geocoding`
* **UI:** `flutter_screenutil`, `flutter_svg`, `shimmer`, `table_calendar`, `video_player`, `smooth_page_indicator`
* **Storage:** `shared_preferences` (cache and settings)
* **Localization:** `intl` with English and Arabic (RTL)
* **Design:** Figma

## ⚠️ Known Limitations

* **Images:** the image storage subscription is currently expired, so server images may return 403 and fall back to placeholders. This is an external issue, not an app bug.
* **Collar pairing** is local only: the backend has no pairing API yet, so linking uses a demo serial number.
* **Notifications** are not part of the app yet because the backend has no notifications API.

## 🚀 Future Roadmap
- [ ] **Push Notifications:** Alerts for health anomalies and geofencing breaches (needs a backend notifications API).
- [ ] **Real Collar Pairing:** A pairing flow with a backend endpoint.
- [ ] **AI Model Optimization:** Retraining with larger datasets for higher accuracy.
- [ ] **Long-term Analytics:** Weekly and monthly pet health trend charts.