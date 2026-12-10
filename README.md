# صيدلية صغيرة — تطبيق فلاتر (مشروع الكورس)

تطبيق لمتجر صغير (صيدلية) بيحل تلات مشاكل يومية: صاحب الصيدلية مش عارف إيه اللي قرب يخلص من المخزون،
ولا إيه اللي قرب ينتهي تاريخه، والطلبيات بتيجي على التليفون والورق. العميل بينزل يسأل "عندك؟" وهو مش عارف.

نفس الكود بيطلع منه نسختين: نسخة لصاحب الصيدلية (`owner`) ونسخة للعميل (`user`).

## اللي اتعمل لحد دلوقتي

المرحلة الأولى من الخطة (الإعداد) + أول مسار كامل للمنتجات:

- نسختين flavors من نفس الكود، كل واحدة باسم و applicationId مختلفين.
- إعداد التبعيات بـ get_it في مكان واحد (`lib/core/di/injection.dart`).
- راوتر بسيط بالـ named routes، والراوت الأولي جاي من إعدادات النسخة.
- ثيم واحد Material 3.
- معالجة الأخطاء: `AppException` في الطبقات الداخلية بتتحول لـ `Failure` للواجهة.
- الحالات الأربعة (Loading / Empty / Error / Success) في `lib/core/widgets/state_views.dart` ومستخدمة في الشاشتين.
- feature المنتجات كامل بالطبقات التلاتة: entity + repository interface + تنفيذ + Cubit + شاشتين.
- السلة كاملة على Hive: إضافة، قراءة، تعديل كمية، حذف، وإجمالي محسوب. بتفضل موجودة بعد ما تقفل التطبيق.
- شاشة السلة (`/cart`) بزرار في شريط المتجر عليه عدد الأصناف، والأربع حالات فيها كذلك.
- 8 اختبارات: 3 للمنتجات، 3 للسلة، و2 للواجهة (موبايل صغير وتابلت) بتتأكد إن مفيش overflow.

## شكل الواجهة

- ثيم Material 3 بلون أخضر هادي، كروت بحواف ناعمة وحد رمادي فاتح.
- كل قسم ليه أيقونة ولون (`lib/core/utils/category_style.dart`).
- شريط بحث فوق القائمة + chips للأقسام، والفلترة كلها في `ProductsCubit` مش في الشاشة.
- شارة المخزون: متاح، آخر كمية (5 أو أقل)، خلص. ونسخة المالك بتظهر الكمية بالرقم.
- التطبيق عربي بالكامل من اليمين للشمال (`locale: ar` + `flutter_localizations`).

## Firebase

- المشروع: `pharmacy-shop-13d99` (خطة Spark، من غير أي تفعيل للفوترة).
- تسجيل الدخول بالإيميل وكلمة السر، والدور بيتقرأ من `users/{uid}`، والتسجيل بيعمل حساب عميل دايماً.
- المنتجات والطلبات بيتقروا من Firestore كـ stream، فأي تغيير بيوصل للشاشة لحظياً.
- ملف `android/app/google-services.json` جوه الريبو وفيه الـ client بتاع النسختين.
- قواعد الأمان في `firestore.rules`: قراءة المنتجات للكل، والعميل بيقرا ويعدل مستنده وطلباته هو بس، والمنتجات وتغيير حالة الطلب للمالك بس. دور المالك بيتحدد من كونسول Firebase مش من التطبيق.

لو الملفات دي مش موجودة عندك، شغّل `flutter pub get` وبعدها `flutter run` بالـ flavor اللي عايزه.

## إزاي تشغل النسختين

```bash
flutter pub get

# نسخة صاحب الصيدلية
flutter run --flavor owner -t lib/main_owner.dart

# نسخة العميل
flutter run --flavor user -t lib/main_user.dart
```

الاتنين بيتنصبوا على نفس الموبايل في نفس الوقت، لأن الـ applicationId مختلف:

- العميل: `com.example.pharmacy_shop`
- المالك: `com.example.pharmacy_shop.owner`

## نسخة واحدة بأمر واحد

في VS Code اختار الـ launch config "Pharmacy Both flavors (build, install, then debug the user app)" واضغط F5.
الـ preLaunchTask بيبني النسختين وينزلهم على الموبايل، وبعدها بيفتح نسخة العميل في وضع الديباج.
نفس التاسك متاح كـ default build task بـ Ctrl+Shift+B.

## المعمارية

الطبقات: `presentation` → `domain` ← `data`. الدومين مش عارف Flutter ولا Firebase ولا Hive.
الـ Repository interface في الدومين، والتنفيذ في الداتا.

```
lib/
├── main_owner.dart
├── main_user.dart
├── app/
│   ├── app.dart            (MaterialApp)
│   ├── app_config.dart     (إعدادات كل نسخة)
│   ├── app_router.dart     (الراوتس)
│   └── theme.dart
├── core/
│   ├── di/injection.dart   (تسجيل get_it)
│   ├── error/              (AppException و Failure)
│   ├── utils/              (تنسيق السعر)
│   └── widgets/            (حالات التحميل والفاضي والخطأ)
└── features/
    └── products/
        ├── data/
        │   ├── datasources/
        │   └── repositories/
        ├── domain/
        │   ├── entities/
        │   └── repositories/
        └── presentation/
            ├── cubit/
            ├── pages/
            └── widgets/
```

مسار واحد كامل (شاشة المنتجات):

1. الشاشة بتفتح فبتعمل `ProductsCubit` من get_it وتنده `loadProducts()`.
2. الـ Cubit بينده `ProductsRepository.getProducts()`.
3. `ProductsRepositoryImpl` بينده `ProductsRemoteDataSource.fetchProducts()`.
4. الـ Cubit بيبعت `ProductsLoaded` أو `ProductsEmpty` أو `ProductsError`.
5. الشاشة بتعمل `switch` على الحالات الأربعة. مفيش أي منطق جوه الـ widget.

## الحزم وليه

| الحزمة | ليه |
| --- | --- |
| `flutter_bloc` | Cubit لكل شاشة، وحالات sealed. |
| `get_it` | حقن التبعيات بكود عادي، من غير code generation. |
| `flutter_lints` | قواعد التحليل. |
| `hive_flutter` | تخزين السلة على الموبايل. |
| `flutter_localizations` | عشان التطبيق يبقى عربي RTL من غير حزم خارجية. |

مفيش حزم code generation (build_runner / freezed / injectable / hive_generator) عن قصد:
الكود مكتوب بإيده، أسهل في القراءة والمناقشة.

## الـ data model (المخطط)

- Firestore: `products`، `orders`، `users`. الأصناف جوه الطلب نفسه، والسعر بيتحفظ وقت الشراء.
- Hive: box اسمه `cart` شغال دلوقتي، وبيخزّن map لكل صنف (`name`, `price`, `quantity`) من غير adapters.
- Hive لسه: `favorites` و`settings`.

## الاختبارات

```bash
flutter analyze   # No issues found
flutter test      # 3 tests passed
```

## الاستجابة لأحجام الشاشات

مفيش حزم زيادة، كله أدوات Flutter العادية:

- `columnsForWidth` في `lib/core/utils/responsive.dart`: عمود واحد أقل من 600، عمودين من 600، وتلاتة من 900.
- `ProductsGrid` بيفتح `LayoutBuilder` ويختار `ListView` أو `GridView` حسب عدد الأعمدة، وارتفاع الكارت ثابت (`mainAxisExtent`) فمفيش overflow.
- `AdaptiveContent` بيحط أقصى عرض 900 للمحتوى على الشاشات الكبيرة.
- الكارت نفسه `Row` فيه `Expanded` للنصوص و`maxLines` مع `ellipsis`، فالاسم الطويل مش بيكسر الشكل.
- بيشتغل في الوضع الطولي والعرضي، والاتجاه RTL جاي من اللغة العربية نفسها.

لقطات من الشاشات الحقيقية في `docs/screenshots`:

| الملف | إيه فيه |
| --- | --- |
| `01-shop-phone.png` | نسخة العميل، موبايل 390x844، عمود واحد |
| `02-shop-landscape.png` | نسخة العميل، عرضي 844x390، عمودين |
| `03-shop-tablet.png` | نسخة العميل، تابلت 1024x768، تلات أعمدة |
| `04-owner-phone.png` | نسخة المالك، الكميات ظاهرة |
| `05-owner-tablet.png` | نسخة المالك على التابلت |
| `06-shop-phone-new-ui.png` | الشكل الجديد بعد تحسين الواجهة |
| `07-shop-tablet-new-ui.png` | الشكل الجديد على التابلت |

اللقطات متصورة من نسخة الويب من نفس الكود (`flutter build web -t lib/main_user.dart` و `lib/main_owner.dart`)،
لأن مفيش محاكي أندرويد في البيئة اللي اتبنى فيها المشروع.

## اللي لسه

- مرحلة Firebase: مشروع Firebase، Authentication، Firestore، والـ rules.
- CRUD المخزون من نسخة المالك.
- المفضلة على Hive.
- الطلبات وحالاتها.
- شاشات النواقص وقرب الانتهاء ومبيعات اليوم.
- أيقونة مختلفة لكل نسخة، ولقطات الشاشة في `docs/screenshots`.

## الميزات

### صاحب الصيدلية
- مخزون كامل: إضافة، تعديل، حذف، وكل منتج بيتحفظ في Firestore.
- شاشة كمية قليلة وشاشة منتجات هتنتهي خلال 30 يوم، والاتنين من كروت الملخص فوق.
- طلبات العملاء بترتيب الأحدث، مع قبول / جاهز / تم التسليم / رفض، وزر اتصال بالعميل.
- تعطيل منتج (ظاهر للعملاء) بيخفيه من متجر العميل على طول.

### العميل
- تصفح بالأقسام والبحث، وشارة المخزون على كل منتج.
- تفاصيل المنتج مع ملاحظة التوصيل.
- سلة على Hive بتفضل موجودة بعد قفل التطبيق.
- مفضلة على Hive بقلب على كل منتج.
- إتمام الطلب: اسم، موبايل، توصيل أو استلام، عنوان، ملاحظات، دفع كاش.
- طلباتي بخط حالة بيتحدث لحظياً، وتفاصيل كل طلب، و"اطلب تاني" للطلبات اللي اتسلمت.

### مشترك
- تسجيل دخول وإنشاء حساب، وشاشة دخول قبل أي حاجة.
- بانر "مفيش اتصال بالإنترنت" مع زرار جرب تاني، وكل شاشة فيها حالة خطأ بزرار إعادة محاولة.
- عربي بالكامل من اليمين للشمال، ومتجاوب من موبايل صغير لتابلت عريض.

التفاصيل الكاملة للمعمارية في [`docs/architecture.md`](docs/architecture.md).
