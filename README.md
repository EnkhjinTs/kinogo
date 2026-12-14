# KinoGo — кино үзэх мобайл апп

Мобайл программчлалын хичээлийн багийн төсөл. Flutter дээр бичсэн.

- **Firebase Authentication** — имэйлээр бүртгүүлэх, нэвтрэх, нууц үг сэргээх
- **Cloud Firestore** — хэрэглэгч бүрийн үзсэн киноны түүх
- **TMDB API** — алдартай, өндөр үнэлгээтэй кино, төрлөөр шүүх, хайлт, трейлер
- **Манай Movie API** (Node.js + PostgreSQL, BED411) — кинонд сэтгэгдэл, үнэлгээ үлдээх
- Демо сарын багц, түрээс (★7.0+ кино багцад багтана)

## Хавтасны бүтэц

```
lib/
├── main.dart                   # Firebase эхлүүлэх, доод цэс, багц/түрээс
├── common.dart                 # Өнгө, theme, жижиг функцууд
├── firebase_options.dart       # flutterfire configure үүсгэсэн
├── config/env.dart             # API key, Movie API хаяг
├── models/                     # movie, review, rental
├── services/
│   ├── tmdb_service.dart       # TMDB API дуудлага
│   ├── review_api.dart         # Манай Movie API дуудлага
│   └── history_service.dart    # Firestore
├── screens/                    # home, search, plan, profile, login, movie_page
└── widgets/                    # movie_card, movie_poster, reviews_section, message_view
```

---

## 0. GitHub руу push хийхээс өмнө ЗААВАЛ

`lib/` дотор **android-studio-rabbit2-patch3-windows.exe (1.5 GB)** байсан бөгөөд анхны commit-д орчихсон. GitHub 100 MB-аас том файл хүлээж авдаггүй тул push хийхэд алдаа заана.

1. Эдгээр файлыг `lib/`-ээс **устгана** (exe хэрэгтэй бол Downloads руу зөөнө):
   - `lib/android-studio-rabbit2-patch3-windows.exe`
   - `lib/movie-api-final-files.zip`, `lib/movie-api-js.zip`
   - `lib/lolokino_movies.dart` (одоо кинонууд API-аас ирдэг тул хэрэггүй болсон)
2. GitHub руу одоогоор юу ч push хийгдээгүй байгаа тул git түүхийг шинээр эхлүүлэхэд хамгийн амар. VS Code терминал дээр:

```powershell
Remove-Item -Recurse -Force .git
git init
```

Ингэхэд 1.5 GB-ын хуучин commit хамт устаж, дискний зай чөлөөлөгдөнө. Код өөрөө устахгүй.

---

## 1. Тохиргоо

```powershell
flutter pub get
Copy-Item env.example.json env.json
```

`env.json` дотор TMDB key-гээ бичнэ (https://www.themoviedb.org → Settings → API → **API Key**, үнэгүй):

```json
{
  "TMDB_API_KEY": "таны_key",
  "MOVIE_API_URL": "http://10.0.2.2:5000"
}
```

`env.json` нь `.gitignore`-д байгаа тул GitHub руу орохгүй. Key-гээ багийнхандаа чатаар өгнө.

**Firestore Rules:** Firebase Console → Firestore Database → Rules таб руу орж `firestore.rules` файлын агуулгыг тавиад **Publish** дарна.

**Ажиллуулах:** VS Code дээр **F5** (`.vscode/launch.json` нь `env.json`-ийг автоматаар уншина). Терминалаар бол:

```powershell
flutter run --dart-define-from-file=env.json
```

Тест: `flutter test`

### Movie API сервер (сэтгэгдэл)

Сэтгэгдэл хэсэг ажиллахын тулд BED411-ийн Movie API сервер асаалттай байх ёстой. Тэр төслийн хавтсанд:

```powershell
npm run dev
```

- **Android эмулятор:** `MOVIE_API_URL` нь `http://10.0.2.2:5000` хэвээрээ байна (эмуляторын хувьд компьютерийн localhost).
- **Жинхэнэ утас:** утас, компьютер нэг Wi-Fi-д байх ёстой. `ipconfig`-оор компьютерийн IPv4 хаягийг олоод `http://192.168.x.x:5000` гэж бичнэ. Windows Firewall 5000 портыг хааж магадгүй.
- **Chrome (web):** `http://localhost:5000`. Серверт CORS идэвхтэй байх шаардлагатай.

Сервер асаагүй үед ч апп ажиллана, зөвхөн сэтгэгдэл хэсэгт "холбогдож чадсангүй" гэж гарна.

TMDB-ийн кино манай API-д нэр, оноороо холбогдоно. Тухайн кино манай санд байхгүй бол анхны сэтгэгдэл бичих үед `POST /movies`-оор автоматаар нэмэгдэнэ.

---

## 2. Багаар GitHub-д push хийх

Repo: https://github.com/EnkhjinTs/kinogo
Repo эзэмшигч **Settings → Collaborators** хэсэгт бусад гишүүдийг нэмнэ.

| Гишүүн | Branch | Файлууд |
|---|---|---|
| Гишүүн 1 | `main` (суурь) | `pubspec.yaml`, `pubspec.lock`, `.metadata`, `analysis_options.yaml`, `.gitignore`, `env.example.json`, `README.md`, `firebase.json`, `firestore.rules`, `.vscode/`, `android/`, `ios/`, `web/`, `windows/`, `linux/`, `macos/`, `lib/main.dart`, `lib/common.dart`, `lib/firebase_options.dart`, `lib/models/rental.dart`, `lib/services/history_service.dart`, `lib/screens/login_form.dart`, `lib/screens/profile_tab.dart`, `lib/screens/plan_tab.dart` |
| Гишүүн 2 | `feature/tmdb` | `lib/config/`, `lib/models/movie.dart`, `lib/services/tmdb_service.dart`, `lib/screens/home_tab.dart`, `lib/screens/search_tab.dart`, `lib/screens/movie_page.dart`, `lib/widgets/movie_card.dart`, `lib/widgets/movie_poster.dart`, `lib/widgets/message_view.dart`, `test/` |
| Гишүүн 3 | `feature/reviews-api` | `lib/models/review.dart`, `lib/services/review_api.dart`, `lib/widgets/reviews_section.dart` |

2 хүнтэй бол Гишүүн 3-ын хэсгийг Гишүүн 2 нь хийнэ.

### Гишүүн 1: суурь кодыг main руу

VS Code-ын **Source Control** хэсэгт зөвхөн дээрх хүснэгтийн өөрийн файлуудын хажууд **+** дарж stage хийнэ. Эсвэл терминалаар:

```powershell
git add pubspec.yaml pubspec.lock .metadata analysis_options.yaml .gitignore env.example.json README.md firebase.json firestore.rules .vscode android ios web windows linux macos
git add lib/main.dart lib/common.dart lib/firebase_options.dart lib/models/rental.dart lib/services/history_service.dart lib/screens/login_form.dart lib/screens/profile_tab.dart lib/screens/plan_tab.dart
git commit -m "Суурь бүтэц, Firebase нэвтрэлт, үзсэн түүх"
git branch -M main
git remote add origin https://github.com/EnkhjinTs/kinogo.git
git push -u origin main
```

Push хийхээс өмнө `git status` ажиллуулж `env.json`, `.exe`, `.zip` жагсаалтад **байхгүй** эсэхийг шалгаарай.

### Гишүүн 2, 3: өөрийн хэсгийг branch дээр

Өөрт оногдсон файлуудыг энэ хавтаснаас авна (Drive, чатаар дамжуулж болно). Дараа нь өөрийн компьютер дээр:

```powershell
git clone https://github.com/EnkhjinTs/kinogo.git
cd kinogo
git checkout -b feature/tmdb
# өөрийн файлуудаа lib/ дотор яг ижил байршилд хуулна
git add lib/config lib/models/movie.dart lib/services/tmdb_service.dart lib/screens/home_tab.dart lib/screens/search_tab.dart lib/screens/movie_page.dart lib/widgets/movie_card.dart lib/widgets/movie_poster.dart lib/widgets/message_view.dart test
git commit -m "TMDB API холболт, нүүр, хайлт, киноны дэлгэрэнгүй"
git push -u origin feature/tmdb
```

Гишүүн 3 мөн адил `feature/reviews-api` branch нээгээд өөрийн 3 файлаа оруулна.

GitHub дээр **Compare & pull request** → өөр гишүүнээр шалгуулаад → **Merge**. Хүн бүр өөр файл засах тул conflict гарахгүй. Гурван хэсэг бүгд merge болсны дараа апп бүтнээрээ ажиллана. Дараа нь хүн бүр:

```powershell
git checkout main
git pull origin main
flutter pub get
```

Цаашид ч `main` дээр шууд push хийхгүй, үргэлж branch → pull request → merge дарааллаар явна.

---

## Түгээмэл алдаа

| Алдаа | Шийдэл |
|---|---|
| `TMDB API key олдсонгүй` | `env.json` байгаа эсэх, F5-аар (эсвэл `--dart-define-from-file=env.json`-тэй) ажиллуулсан эсэх |
| `TMDB API key буруу байна` | v3 **API Key**-г хуулсан эсэх (Read Access Token биш) |
| Сэтгэгдэл: `Movie API-тай холбогдож чадсангүй` | `npm run dev` асаалттай эсэх, `MOVIE_API_URL` зөв эсэх |
| Түүх уншиж чадсангүй | Firestore Rules-ээ publish хийсэн эсэх |
| Push: `file exceeds GitHub's file size limit` | 0-р алхмыг хийгээгүй байна |

Киноны мэдээлэл: [TMDB](https://www.themoviedb.org). This product uses the TMDB API but is not endorsed or certified by TMDB.
