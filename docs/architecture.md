# معمارية التطبيق

## نظرة سريعة

التطبيق مقسم لثلاث طبقات لكل feature، والاتجاه واحد: الواجهة تعرف الطبقة اللي تحتها، واللي تحت ما يعرفش اللي فوق.

```
presentation  (Pages + Cubit + States)
      |
      v
domain        (Entities + Repository interfaces)
      ^
      |
data          (Data sources + Repository implementations + Models)
```

- **domain**: الكيانات (`Product`, `CartItem`, `Order`, `AppUser`, `FavoriteProduct`) وعقود المستودعات. مفيش فيها أي كود خاص بـ Flutter أو Firebase، وده اللي بيخلي القواعد سهلة الاختبار.
- **data**: التنفيذ الفعلي. مصدر بيانات واحد لكل feature (`Firestore` أو `Hive`) + تنفيذ المستودع اللي بيحوّل أخطاء المكتبات لـ `AppException`.
- **presentation**: `Cubit` بيمسك الحالة، و`State` sealed بـ أربع حالات (`Loading`, `Loaded`, `Empty`, `Error`)، والشاشات بتقرأ الحالة وبس. مفيش منطق أعمال جوه الودجت.

## إدارة الحالة

- كل feature ليها Cubit وحالة sealed خاصة بيها.
- الحالة بتتبني بالـ `switch` في الشاشة، فلو ضفت حالة جديدة الكومبايلر هيوقفك لحد ما تتعامل معاها.
- المصادر الحية (المنتجات والطلبات) بتيجي كـ `Stream` من Firestore، فالـ Cubit بيعمل subscribe والتحديث بيوصل للشاشة لوحده من غير ما حد يعمل refresh.
- الأخطاء بتطلع من الـ data layer كـ `AppException` برسالة عربية مفهومة، والـ Cubit بيحولها لـ `Failure`، والشاشة بتعرضها في `AsyncErrorView` ومعاها زرار "جرب تاني".

## حقن التبعيات

كل حاجة بتتسجل في مكان واحد: `lib/core/di/injection.dart` بـ `get_it` مكتوب بالإيد، من غير code generation.

- `registerLazySingleton` للـ data sources والمستودعات (نسخة واحدة تكفي).
- `registerFactory` للـ Cubits، عشان كل شاشة تاخد Cubit نضيف وتقفله لما تقفل.

## البيانات

### Firestore

```
products/{productId}
  name: string
  category: string
  price: number
  quantity: number
  isActive: boolean
  expiryDate: timestamp | null

orders/{orderId}
  userId: string
  customerName: string
  phone: string
  deliveryType: 'pickup' | 'delivery'
  address: string
  note: string
  items: [{ productId, name, price, quantity }]
  status: 'pending' | 'accepted' | 'ready' | 'delivered' | 'rejected'
  total: number
  createdAt: timestamp

users/{uid}
  name: string
  email: string
  role: 'owner' | 'user'
  createdAt: timestamp
```

قواعد الأمان (في `firestore.rules`): قراءة المنتجات متاحة للكل، وكتابتها للمالك بس. العميل بيقرا ويعدل مستنده هو بس وحقل `role` مقفول عليه، وبيقرا ويكتب طلباته هو بس وحالة الطلب بتتغير من المالك. أي حاجة تانية مرفوضة.

### Hive

- `cart`: أصناف السلة (شنطة محلية، شغالة من غير نت).
- `favorites`: المنتجات المفضلة.

### Firebase Auth

تسجيل الدخول بالإيميل وكلمة السر. الدور بييجي من مستند `users/{uid}`، وعلى أساسه التطبيق بيفتح لوحة المالك أو واجهة العميل، والـ `AuthGate` هو اللي بيقرر. التسجيل من التطبيق بيعمل حساب بدور `user` دايماً، ودور المالك بيتحدد من كونسول Firebase (Firestore ← `users` ← المستند ← `role` = `owner`)، فمحدش يقدر يرقّي نفسه من التطبيق.

## النسختين (Flavors)

نفس الكود بيطلع تطبيقين:

| | owner | user |
|---|---|---|
| applicationId | com.example.pharmacy_shop.owner | com.example.pharmacy_shop |
| الاسم | صيدلية - المالك | صيدلية |
| الأيقونة | `src/owner/res/mipmap-*` | `src/user/res/mipmap-*` |
| نقطة البداية | `lib/main_owner.dart` | `lib/main_user.dart` |
| الشاشة الأولى | لوحة المخزون | المتجر |

ملف واحد `android/app/google-services.json` فيه الاتنين، والـ Gradle بيختار الـ client المناسب حسب الـ applicationId.

## المسارات

| المسار | الشاشة |
|---|---|
| `/shop` | المتجر |
| `/cart` | السلة |
| `/checkout` | إتمام الطلب |
| `/orders` | طلباتي |
| `/profile` | حسابي |
| `/owner/products` | مخزون الصيدلية |
| `/owner/orders` | طلبات العملاء |

## دورة حياة الطلب

1. العميل بيضيف للسلة (Hive).
2. من السلة لإتمام الطلب: اسم، موبايل، توصيل أو استلام، عنوان، ملاحظات، دفع كاش.
3. الطلب بيتكتب في `orders` بحالة `pending`، والسلة بتتفضى.
4. صاحب الصيدلية بيشوفه في طلبات العملاء ويحركه: `pending` ← `accepted` ← `ready` ← `delivered`، أو `rejected`.
5. العميل بيشوف الحالة بتتغير لحظياً لأن الشاشة مشتركة في الـ stream.

## الاختبارات

- اختبارات وحدة للـ Cubits بمستودعات وهمية (نجاح، فاضي، فشل).
- اختبارات واجهة على مقاس موبايل صغير وتابلت عريض بتتأكد إن مفيش overflow.
- `flutter analyze` نضيف بدون تحذيرات.
