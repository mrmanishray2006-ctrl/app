# Smart QR Billing & Store Management — Implementation Plan

A production-ready Flutter mobile app (Android-first) with an **Appwrite** backend, supporting two roles: **Owner** and **Customer**.

---

## User Review Required

> [!IMPORTANT]
> **Appwrite Project**: This plan assumes you have (or will create) an Appwrite Cloud project. I will scaffold a local `appwrite.json` config, but you will need to provide your **Project ID** and **Endpoint** before the app can connect. Do you already have one set up?

> [!IMPORTANT]
> **UPI Payment Gateway**: For production UPI payments, you need a merchant account with a payment gateway (Razorpay, PhonePe, PayU, etc.). For the initial build I will integrate **Razorpay** (`razorpay_flutter`) with a test-mode key. Is Razorpay acceptable, or do you prefer another provider?

> [!WARNING]
> **Apple Developer Account**: iOS support requires an Apple Developer membership ($99/year) for camera permissions and UPI deep links. This plan targets **Android first**; iOS config will be added but cannot be fully tested without a Mac + Xcode.

---

## Open Questions

1. **Appwrite Hosting** — Are you using **Appwrite Cloud** (cloud.appwrite.io) or a self-hosted Appwrite instance? This affects the endpoint URL and function deployment method.
2. **Payment Gateway** — Razorpay is assumed. If you prefer PhonePe Gateway, PayU, or raw UPI Intent (`upi_intent` package), let me know.
3. **Subscription Billing** — Should the owner subscription be billed through the same UPI gateway, or will you manage it manually/externally?
4. **Product Images** — Should product images be captured from the phone camera, picked from gallery, or both?
5. **Multi-store** — Can one owner operate multiple stores, or is it one store per owner?
6. **Notifications** — Do you want push notifications (FCM) for low stock / payment / subscription alerts, or in-app only for now?

---

## Tech Stack

| Layer | Technology | Version / Notes |
|---|---|---|
| **Frontend** | Flutter (Dart) | Latest stable (3.x) |
| **State Mgmt** | Riverpod 3 + `riverpod_generator` | Feature-first, compile-safe |
| **Backend** | Appwrite Cloud | SDK `appwrite: ^25.2.0` (client), `dart_appwrite` (server) |
| **QR Generation** | `qr_flutter` | Render QR as widget + export to image |
| **QR Scanning** | `mobile_scanner` | ML Kit / Vision-based, high perf |
| **PDF Export** | `pdf` + `printing` | Generate QR PDFs, share/download |
| **UPI Payments** | `razorpay_flutter` | Test mode initially; server-side verification |
| **Routing** | `go_router` | Declarative, role-based guards |
| **Image Handling** | `image_picker` + Appwrite Storage | Camera/gallery → upload |
| **Local Storage** | `shared_preferences` | Auth token caching |
| **Serialization** | `freezed` + `json_serializable` | Immutable models, codegen |
| **Code Quality** | `flutter_lints`, `build_runner` | Linting + codegen |

---

## Project Architecture

```
smart_qr_billing/
├── lib/
│   ├── main.dart                       # Entry point, ProviderScope, GoRouter
│   ├── app.dart                        # MaterialApp wrapper
│   ├── core/
│   │   ├── config/
│   │   │   ├── app_config.dart         # Appwrite endpoint, project ID, env
│   │   │   └── theme.dart              # AppTheme (dark/light, colors, typography)
│   │   ├── constants/
│   │   │   ├── app_constants.dart      # Roles, collection IDs, bucket IDs
│   │   │   └── route_names.dart        # Named route constants
│   │   ├── providers/
│   │   │   ├── appwrite_provider.dart  # Client, Account, Databases, Storage singletons
│   │   │   └── auth_provider.dart      # Current user + role state
│   │   ├── router/
│   │   │   └── app_router.dart         # GoRouter with role-based redirect guards
│   │   ├── services/
│   │   │   ├── auth_service.dart       # Sign up, login, logout, get session
│   │   │   └── notification_service.dart
│   │   ├── utils/
│   │   │   ├── validators.dart
│   │   │   ├── formatters.dart         # Currency, date, GST formatting
│   │   │   └── qr_utils.dart           # QR value encoder/decoder
│   │   └── widgets/                    # Shared reusable widgets
│   │       ├── app_button.dart
│   │       ├── app_text_field.dart
│   │       ├── loading_overlay.dart
│   │       ├── error_widget.dart
│   │       ├── stat_card.dart
│   │       └── empty_state.dart
│   │
│   ├── features/
│   │   ├── auth/                       # ── Authentication Feature ──
│   │   │   ├── data/
│   │   │   │   └── auth_repository.dart
│   │   │   ├── domain/
│   │   │   │   └── user_model.dart
│   │   │   └── presentation/
│   │   │       ├── screens/
│   │   │       │   ├── splash_screen.dart
│   │   │       │   ├── login_screen.dart
│   │   │       │   └── signup_screen.dart
│   │   │       └── providers/
│   │   │           └── auth_notifier.dart
│   │   │
│   │   ├── owner/                      # ── Owner Feature Module ──
│   │   │   ├── dashboard/
│   │   │   │   ├── data/
│   │   │   │   │   └── dashboard_repository.dart
│   │   │   │   └── presentation/
│   │   │   │       ├── screens/
│   │   │   │       │   └── owner_dashboard_screen.dart
│   │   │   │       ├── widgets/
│   │   │   │       │   ├── sales_summary_card.dart
│   │   │   │       │   ├── low_stock_alert_card.dart
│   │   │   │       │   └── subscription_status_card.dart
│   │   │   │       └── providers/
│   │   │   │           └── dashboard_notifier.dart
│   │   │   │
│   │   │   ├── products/
│   │   │   │   ├── data/
│   │   │   │   │   └── product_repository.dart
│   │   │   │   ├── domain/
│   │   │   │   │   └── product_model.dart
│   │   │   │   └── presentation/
│   │   │   │       ├── screens/
│   │   │   │       │   ├── product_list_screen.dart
│   │   │   │       │   └── product_form_screen.dart
│   │   │   │       ├── widgets/
│   │   │   │       │   ├── product_card.dart
│   │   │   │       │   └── product_search_bar.dart
│   │   │   │       └── providers/
│   │   │   │           └── product_notifier.dart
│   │   │   │
│   │   │   ├── qr_management/
│   │   │   │   ├── data/
│   │   │   │   │   └── qr_repository.dart
│   │   │   │   └── presentation/
│   │   │   │       ├── screens/
│   │   │   │       │   ├── qr_list_screen.dart
│   │   │   │       │   └── qr_detail_screen.dart
│   │   │   │       ├── widgets/
│   │   │   │       │   └── qr_card.dart
│   │   │   │       └── providers/
│   │   │   │           └── qr_notifier.dart
│   │   │   │
│   │   │   ├── pdf_export/
│   │   │   │   ├── data/
│   │   │   │   │   └── pdf_service.dart
│   │   │   │   └── presentation/
│   │   │   │       ├── screens/
│   │   │   │       │   └── pdf_export_screen.dart
│   │   │   │       └── providers/
│   │   │   │           └── pdf_notifier.dart
│   │   │   │
│   │   │   ├── inventory/
│   │   │   │   ├── data/
│   │   │   │   │   └── inventory_repository.dart
│   │   │   │   └── presentation/
│   │   │   │       ├── screens/
│   │   │   │       │   └── inventory_screen.dart
│   │   │   │       ├── widgets/
│   │   │   │       │   └── stock_level_indicator.dart
│   │   │   │       └── providers/
│   │   │   │           └── inventory_notifier.dart
│   │   │   │
│   │   │   ├── sales/
│   │   │   │   ├── data/
│   │   │   │   │   └── sales_repository.dart
│   │   │   │   └── presentation/
│   │   │   │       ├── screens/
│   │   │   │       │   ├── sales_dashboard_screen.dart
│   │   │   │       │   └── order_history_screen.dart
│   │   │   │       ├── widgets/
│   │   │   │       │   ├── sales_chart.dart
│   │   │   │       │   └── order_card.dart
│   │   │   │       └── providers/
│   │   │   │           └── sales_notifier.dart
│   │   │   │
│   │   │   ├── subscription/
│   │   │   │   ├── data/
│   │   │   │   │   └── subscription_repository.dart
│   │   │   │   ├── domain/
│   │   │   │   │   └── subscription_model.dart
│   │   │   │   └── presentation/
│   │   │   │       ├── screens/
│   │   │   │       │   └── subscription_screen.dart
│   │   │   │       └── providers/
│   │   │   │           └── subscription_notifier.dart
│   │   │   │
│   │   │   └── settings/
│   │   │       ├── data/
│   │   │       │   └── store_settings_repository.dart
│   │   │       ├── domain/
│   │   │       │   └── store_model.dart
│   │   │       └── presentation/
│   │   │           ├── screens/
│   │   │           │   └── store_settings_screen.dart
│   │   │           └── providers/
│   │   │               └── settings_notifier.dart
│   │   │
│   │   └── customer/                   # ── Customer Feature Module ──
│   │       ├── scanner/
│   │       │   └── presentation/
│   │       │       ├── screens/
│   │       │       │   └── scanner_screen.dart
│   │       │       └── providers/
│   │       │           └── scanner_notifier.dart
│   │       │
│   │       ├── cart/
│   │       │   ├── data/
│   │       │   │   └── cart_repository.dart
│   │       │   ├── domain/
│   │       │   │   ├── cart_model.dart
│   │       │   │   └── cart_item_model.dart
│   │       │   └── presentation/
│   │       │       ├── screens/
│   │       │       │   └── cart_screen.dart
│   │       │       ├── widgets/
│   │       │       │   ├── cart_item_tile.dart
│   │       │       │   └── bill_summary.dart
│   │       │       └── providers/
│   │       │           └── cart_notifier.dart
│   │       │
│   │       ├── checkout/
│   │       │   ├── data/
│   │       │   │   └── payment_repository.dart
│   │       │   ├── domain/
│   │       │   │   ├── order_model.dart
│   │       │   │   └── payment_model.dart
│   │       │   └── presentation/
│   │       │       ├── screens/
│   │       │       │   ├── checkout_screen.dart
│   │       │       │   ├── payment_screen.dart
│   │       │       │   └── receipt_screen.dart
│   │       │       └── providers/
│   │       │           └── checkout_notifier.dart
│   │       │
│   │       └── orders/
│   │           ├── data/
│   │           │   └── order_repository.dart
│   │           └── presentation/
│   │               ├── screens/
│   │               │   └── order_history_screen.dart
│   │               ├── widgets/
│   │               │   └── order_card.dart
│   │               └── providers/
│   │                   └── order_notifier.dart
│   │
│   └── gen/                            # Generated files (freezed, riverpod_generator)
│
├── appwrite/                           # Appwrite Cloud Functions
│   ├── functions/
│   │   ├── create_product_qr/
│   │   │   ├── lib/main.dart
│   │   │   └── pubspec.yaml
│   │   ├── export_qr_pdf/
│   │   │   ├── lib/main.dart
│   │   │   └── pubspec.yaml
│   │   ├── calculate_bill/
│   │   │   ├── lib/main.dart
│   │   │   └── pubspec.yaml
│   │   ├── create_order/
│   │   │   ├── lib/main.dart
│   │   │   └── pubspec.yaml
│   │   ├── verify_payment/
│   │   │   ├── lib/main.dart
│   │   │   └── pubspec.yaml
│   │   ├── deduct_stock/
│   │   │   ├── lib/main.dart
│   │   │   └── pubspec.yaml
│   │   └── check_subscription/
│   │       ├── lib/main.dart
│   │       └── pubspec.yaml
│   └── appwrite.json                   # Appwrite project config
│
├── assets/
│   ├── images/                         # App logo, illustrations
│   ├── fonts/                          # Inter / Outfit font files
│   └── animations/                     # Lottie animations (scanner, success)
│
├── pubspec.yaml
├── analysis_options.yaml
└── README.md
```

---

## Database Schema (Appwrite Collections)

All collections live in a single Appwrite database. Each document uses Appwrite's auto-generated `$id` as the primary key.

### 1. `users`
| Attribute | Type | Required | Notes |
|---|---|---|---|
| `name` | string(128) | ✅ | Display name |
| `email` | string(320) | ✅ | Unique, indexed |
| `role` | enum(`owner`, `customer`) | ✅ | Controls dashboard routing |
| `phone` | string(15) | ❌ | Optional phone |
| `avatarUrl` | string(2048) | ❌ | Profile image |
| `createdAt` | datetime | ✅ | Auto-set on creation |

> Appwrite Auth handles credentials. This collection mirrors profile data.

---

### 2. `stores`
| Attribute | Type | Required | Notes |
|---|---|---|---|
| `ownerId` | string(36) | ✅ | FK → users.$id |
| `storeName` | string(256) | ✅ | |
| `address` | string(512) | ❌ | |
| `logoUrl` | string(2048) | ❌ | |
| `paymentUpiId` | string(128) | ✅ | Owner's merchant UPI |
| `razorpayKeyId` | string(128) | ❌ | For gateway integration |
| `subscriptionStatus` | enum(`active`,`expired`,`trial`) | ✅ | |
| `createdAt` | datetime | ✅ | |

---

### 3. `products`
| Attribute | Type | Required | Notes |
|---|---|---|---|
| `storeId` | string(36) | ✅ | FK → stores.$id |
| `ownerId` | string(36) | ✅ | FK → users.$id |
| `name` | string(256) | ✅ | |
| `sku` | string(64) | ✅ | Unique per store |
| `category` | string(128) | ❌ | |
| `description` | string(2048) | ❌ | |
| `price` | double | ✅ | In INR |
| `stockQty` | integer | ✅ | Current stock |
| `taxPercent` | double | ❌ | GST % |
| `discountPercent` | double | ❌ | |
| `imageUrl` | string(2048) | ❌ | Appwrite Storage URL |
| `qrCodeValue` | string(512) | ✅ | Encoded value in QR |
| `qrCodeUrl` | string(2048) | ❌ | Stored QR image URL |
| `isActive` | boolean | ✅ | Soft delete |
| `createdAt` | datetime | ✅ | |
| `updatedAt` | datetime | ✅ | |

**Indexes**: `storeId`, `ownerId`, `sku`, `category`, `name` (fulltext)

---

### 4. `qr_codes`
| Attribute | Type | Required | Notes |
|---|---|---|---|
| `productId` | string(36) | ✅ | FK → products.$id |
| `storeId` | string(36) | ✅ | FK → stores.$id |
| `qrValue` | string(512) | ✅ | JSON: `{storeId, productId, sku}` |
| `qrImageUrl` | string(2048) | ✅ | Stored in Appwrite Storage |
| `pdfUrl` | string(2048) | ❌ | Individual product PDF |
| `createdAt` | datetime | ✅ | |

---

### 5. `carts`
| Attribute | Type | Required | Notes |
|---|---|---|---|
| `customerId` | string(36) | ✅ | FK → users.$id |
| `storeId` | string(36) | ✅ | FK → stores.$id |
| `status` | enum(`active`,`checked_out`,`abandoned`) | ✅ | |
| `subtotal` | double | ✅ | |
| `tax` | double | ✅ | |
| `discount` | double | ✅ | |
| `total` | double | ✅ | |
| `createdAt` | datetime | ✅ | |
| `updatedAt` | datetime | ✅ | |

---

### 6. `cart_items`
| Attribute | Type | Required | Notes |
|---|---|---|---|
| `cartId` | string(36) | ✅ | FK → carts.$id |
| `productId` | string(36) | ✅ | FK → products.$id |
| `productName` | string(256) | ✅ | Denormalized for perf |
| `quantity` | integer | ✅ | Min 1 |
| `unitPrice` | double | ✅ | Price at time of add |
| `taxPercent` | double | ✅ | |
| `discountPercent` | double | ✅ | |
| `lineTotal` | double | ✅ | (price × qty) after tax/discount |

---

### 7. `orders`
| Attribute | Type | Required | Notes |
|---|---|---|---|
| `cartId` | string(36) | ✅ | FK → carts.$id |
| `customerId` | string(36) | ✅ | FK → users.$id |
| `storeId` | string(36) | ✅ | FK → stores.$id |
| `ownerId` | string(36) | ✅ | FK → users.$id |
| `totalAmount` | double | ✅ | |
| `paymentStatus` | enum(`pending`,`paid`,`failed`,`refunded`) | ✅ | |
| `orderStatus` | enum(`placed`,`confirmed`,`completed`,`cancelled`) | ✅ | |
| `receiptUrl` | string(2048) | ❌ | Generated receipt PDF |
| `createdAt` | datetime | ✅ | |

---

### 8. `order_items`
| Attribute | Type | Required | Notes |
|---|---|---|---|
| `orderId` | string(36) | ✅ | FK → orders.$id |
| `productId` | string(36) | ✅ | FK → products.$id |
| `productName` | string(256) | ✅ | Denormalized |
| `quantity` | integer | ✅ | |
| `unitPrice` | double | ✅ | |
| `lineTotal` | double | ✅ | |

---

### 9. `payments`
| Attribute | Type | Required | Notes |
|---|---|---|---|
| `orderId` | string(36) | ✅ | FK → orders.$id |
| `customerId` | string(36) | ✅ | FK → users.$id |
| `storeId` | string(36) | ✅ | FK → stores.$id |
| `ownerId` | string(36) | ✅ | FK → users.$id |
| `paymentMethod` | string(32) | ✅ | `upi`, `razorpay`, etc. |
| `gatewayPaymentId` | string(128) | ❌ | Razorpay payment_id |
| `gatewayOrderId` | string(128) | ❌ | Razorpay order_id |
| `transactionId` | string(128) | ❌ | UPI txn reference |
| `amount` | double | ✅ | |
| `status` | enum(`initiated`,`success`,`failed`,`refunded`) | ✅ | |
| `paidAt` | datetime | ❌ | |

---

### 10. `subscriptions`
| Attribute | Type | Required | Notes |
|---|---|---|---|
| `ownerId` | string(36) | ✅ | FK → users.$id |
| `planName` | string(64) | ✅ | `basic`, `pro`, `enterprise` |
| `amount` | double | ✅ | Monthly amount |
| `startDate` | datetime | ✅ | |
| `endDate` | datetime | ✅ | |
| `status` | enum(`active`,`expired`,`cancelled`) | ✅ | |
| `autoRenew` | boolean | ✅ | |
| `gatewaySubscriptionId` | string(128) | ❌ | For recurring billing |

---

## Appwrite Storage Buckets

| Bucket ID | Purpose | Max File Size |
|---|---|---|
| `product-images` | Product photos uploaded by owner | 5 MB |
| `qr-images` | Generated QR code PNGs | 1 MB |
| `qr-pdfs` | Exported QR code PDFs | 10 MB |
| `receipts` | Payment receipt PDFs | 5 MB |

---

## Appwrite Cloud Functions

### Function 1: `createProductQr`
- **Trigger**: After product creation (event: `databases.*.collections.products.documents.*.create`)
- **Logic**: Generate QR code image from `{storeId, productId, sku}` → upload PNG to `qr-images` bucket → create `qr_codes` document → update product's `qrCodeUrl`

### Function 2: `exportQrPdf`
- **Trigger**: HTTP execution (owner clicks "Export PDF")
- **Input**: `{storeId, productIds?: string[]}` — if empty, export all
- **Logic**: Fetch products → render QR images + product names into a PDF → upload to `qr-pdfs` bucket → return download URL

### Function 3: `calculateBill`
- **Trigger**: HTTP execution (client calls on cart changes)
- **Input**: `{cartId}`
- **Logic**: Sum cart_items → apply per-item tax & discount → update cart totals (subtotal, tax, discount, total)

### Function 4: `createOrder`
- **Trigger**: HTTP execution (after payment initiation)
- **Input**: `{cartId, customerId}`
- **Logic**: Create order + order_items from cart/cart_items → set cart status to `checked_out` → return orderId

### Function 5: `verifyPayment`
- **Trigger**: HTTP execution (after Razorpay callback)
- **Input**: `{orderId, razorpay_payment_id, razorpay_order_id, razorpay_signature}`
- **Logic**: Verify signature server-side → update payment status → update order paymentStatus → trigger `deductStock`

### Function 6: `deductStock`
- **Trigger**: Called by `verifyPayment` after success
- **Logic**: For each order_item, reduce product `stockQty` → if stockQty < threshold, flag low stock alert

### Function 7: `checkSubscription`
- **Trigger**: Scheduled CRON (daily at midnight)
- **Logic**: Query subscriptions where `endDate < now` and `status = active` → set to `expired` → update store's `subscriptionStatus`

---

## Security Rules (Appwrite Permissions)

```
users:         read("user:{userId}") | write("user:{userId}")
stores:        read("any")           | write("user:{ownerId}")
products:      read("any")           | write("user:{ownerId}")
qr_codes:      read("any")           | write("user:{ownerId}")
carts:         read("user:{customerId}") | write("user:{customerId}")
cart_items:     read("user:{customerId}") | write("user:{customerId}")
orders:        read("user:{customerId}", "user:{ownerId}") | write(server-only via functions)
order_items:   read("user:{customerId}", "user:{ownerId}") | write(server-only)
payments:      read("user:{customerId}", "user:{ownerId}") | write(server-only)
subscriptions: read("user:{ownerId}") | write(server-only)
```

> [!NOTE]
> Order creation, payment processing, and stock deduction are done through **server-side Cloud Functions** using an API key, not client-side writes. This prevents tampering.

---

## Key Business Logic

### QR Code Value Format
```json
{
  "v": 1,
  "sid": "store_abc123",
  "pid": "prod_xyz789",
  "sku": "WIDGET-001"
}
```
Base64-encoded and embedded in the QR. The scanner decodes and looks up the product.

### Cart → Order → Payment Flow
```mermaid
sequenceDiagram
    participant C as Customer App
    participant AW as Appwrite
    participant RZ as Razorpay
    
    C->>AW: Scan QR → Add to cart
    C->>AW: calculateBill(cartId)
    AW-->>C: Updated totals
    C->>AW: createOrder(cartId)
    AW-->>C: orderId + Razorpay order_id
    C->>RZ: Open Razorpay checkout
    RZ-->>C: Payment callback
    C->>AW: verifyPayment(orderId, razorpay_*)
    AW->>RZ: Verify signature (server-side)
    RZ-->>AW: Valid
    AW->>AW: Update payment ✓, deduct stock
    AW-->>C: Success + receipt
```

### Subscription Access Control
- On app launch, check `stores.subscriptionStatus`
- If `expired`: show banner, disable product add/edit, disable PDF export
- Dashboard and read-only sales remain accessible
- `checkSubscription` CRON runs daily to auto-expire

---

## UI / Design System

### Theme
- **Primary**: Deep Indigo (`#4F46E5`) with gradient to Violet (`#7C3AED`)
- **Surface**: Dark mode default — `#0F172A` background, `#1E293B` cards
- **Accent**: Emerald (`#10B981`) for success, Amber (`#F59E0B`) for warnings
- **Typography**: **Inter** (body) + **Outfit** (headings) from Google Fonts
- **Corners**: 16px radius, glassmorphism on cards
- **Animations**: Smooth page transitions, Lottie for scanner overlay and payment success

### Core Screens (18 total)

| # | Screen | Role | Description |
|---|---|---|---|
| 1 | Splash | Both | App logo + auto-login check |
| 2 | Login | Both | Email/password, role selection |
| 3 | Sign Up | Both | Name, email, password, role |
| 4 | Owner Dashboard | Owner | Sales stats, low stock, subscription |
| 5 | Product List | Owner | Search, filter, sort products |
| 6 | Product Form | Owner | Add/Edit with image upload |
| 7 | QR List | Owner | Grid of all product QR codes |
| 8 | QR Detail | Owner | Single QR preview + download |
| 9 | PDF Export | Owner | Select products → generate PDF |
| 10 | Inventory | Owner | Stock levels, low stock alerts |
| 11 | Sales Dashboard | Owner | Charts: daily/weekly/monthly |
| 12 | Order History (Owner) | Owner | All orders from all customers |
| 13 | Subscription | Owner | Plan details, renew, status |
| 14 | Store Settings | Owner | UPI ID, store name, logo |
| 15 | Customer Home | Customer | Scanner button, recent orders |
| 16 | Scanner | Customer | Camera with QR overlay |
| 17 | Cart / Checkout | Customer | Items, quantities, bill summary |
| 18 | Payment | Customer | Razorpay checkout + receipt |
| 19 | Order History (Cust.) | Customer | Past orders and receipts |

---

## Proposed Changes

### Phase 1 — Project Setup & Core Infrastructure

#### [NEW] Flutter project scaffold
- `flutter create` with package name `com.smartqr.billing`
- Add all dependencies to `pubspec.yaml`
- Configure `analysis_options.yaml`
- Set up asset directories

#### [NEW] [app_config.dart](file:///c:/Users/manish ray/app/lib/core/config/app_config.dart)
- Appwrite endpoint, project ID, database ID, collection IDs, bucket IDs
- Environment-based configuration

#### [NEW] [theme.dart](file:///c:/Users/manish ray/app/lib/core/config/theme.dart)
- Complete dark/light theme with colors, typography, card themes, button themes

#### [NEW] [appwrite_provider.dart](file:///c:/Users/manish ray/app/lib/core/providers/appwrite_provider.dart)
- Singleton providers for Client, Account, Databases, Storage, Functions

#### [NEW] [app_router.dart](file:///c:/Users/manish ray/app/lib/core/router/app_router.dart)
- GoRouter with role-based redirect guards (owner vs customer)

#### [NEW] Shared widgets (`core/widgets/`)
- AppButton, AppTextField, LoadingOverlay, ErrorWidget, StatCard, EmptyState

---

### Phase 2 — Authentication

#### [NEW] Auth feature (`features/auth/`)
- `user_model.dart` — Freezed model with role enum
- `auth_repository.dart` — Appwrite Account SDK calls
- `auth_notifier.dart` — Riverpod AsyncNotifier for auth state
- `splash_screen.dart` — Auto-login check
- `login_screen.dart` — Email/password + role selection
- `signup_screen.dart` — Registration with role

---

### Phase 3 — Owner Features

#### [NEW] Owner Dashboard (`features/owner/dashboard/`)
- Sales summary cards, low stock alerts, subscription status widget
- Pulls aggregated data from orders, products, subscriptions

#### [NEW] Product Management (`features/owner/products/`)
- CRUD operations with image upload
- Auto-triggers QR generation via Cloud Function
- Search, filter by category, sort by name/price/stock

#### [NEW] QR Management (`features/owner/qr_management/`)
- Grid view of all QR codes
- Detail view with download option
- Batch PDF export

#### [NEW] PDF Export (`features/owner/pdf_export/`)
- Uses `pdf` package to render QR grids with product names
- Single-product and all-products export
- Share/download via `printing` package

#### [NEW] Inventory (`features/owner/inventory/`)
- Stock level indicators (green/yellow/red)
- Low stock threshold configuration
- Manual stock adjustment

#### [NEW] Sales & Reports (`features/owner/sales/`)
- Daily/weekly/monthly sales totals
- Order history with filters
- Simple bar/line charts

#### [NEW] Subscription (`features/owner/subscription/`)
- Current plan display
- Renewal date, payment status
- Plan upgrade/renew flow

#### [NEW] Store Settings (`features/owner/settings/`)
- Store name, address, logo upload
- UPI ID configuration
- Razorpay key configuration

---

### Phase 4 — Customer Features

#### [NEW] Scanner (`features/customer/scanner/`)
- `mobile_scanner` camera view with overlay
- Decode QR → fetch product → auto-add to cart
- Debounce to prevent duplicate scans

#### [NEW] Cart (`features/customer/cart/`)
- Cart item list with quantity +/- controls
- Remove item swipe
- Live bill summary (subtotal, tax, discount, total)

#### [NEW] Checkout & Payment (`features/customer/checkout/`)
- Final bill preview
- Razorpay checkout integration
- Payment verification via Cloud Function
- Receipt generation and display

#### [NEW] Order History (`features/customer/orders/`)
- List of past orders with status
- Receipt download

---

### Phase 5 — Appwrite Cloud Functions

#### [NEW] `appwrite/functions/create_product_qr/`
- Dart function: generate QR PNG → upload to storage → create qr_codes doc

#### [NEW] `appwrite/functions/export_qr_pdf/`
- Dart function: fetch products → generate PDF with QR images + names → upload

#### [NEW] `appwrite/functions/calculate_bill/`
- Dart function: sum cart items → apply tax/discount → update cart totals

#### [NEW] `appwrite/functions/create_order/`
- Dart function: cart → order + order_items, mark cart checked_out

#### [NEW] `appwrite/functions/verify_payment/`
- Dart function: verify Razorpay signature → update payment/order status → trigger stock deduction

#### [NEW] `appwrite/functions/deduct_stock/`
- Dart function: reduce product stockQty per order_item

#### [NEW] `appwrite/functions/check_subscription/`
- Dart CRON function: daily check for expired subscriptions

---

### Phase 6 — Polish & Production

- Add error handling and offline-safe patterns
- Add loading states and skeleton loaders
- Add Lottie animations for scanner and payment success
- Add form validation everywhere
- Test all flows end-to-end
- Add Android-specific config (manifest permissions, UPI queries)

---

## Verification Plan

### Automated Tests
```bash
# Unit tests for models, repositories, business logic
flutter test

# Widget tests for critical screens
flutter test test/widget/

# Integration tests for key flows
flutter test integration_test/
```

### Manual Verification
- Run on Android emulator/device
- Complete Owner flow: sign up → add product → verify QR generated → export PDF → view inventory
- Complete Customer flow: sign up → scan QR → add to cart → adjust quantity → checkout → verify payment mock → view receipt
- Verify role-based routing (customer cannot access owner screens)
- Verify subscription expiry blocks premium features
- Verify stock deduction after payment
- Test offline/error states (network off, invalid QR, etc.)

---

> [!TIP]
> This is a large app (~100+ files). I recommend building it in the 6 phases listed above so you can test each phase before moving on. After you approve, I'll begin with **Phase 1 (Project Setup)** and work through sequentially.
