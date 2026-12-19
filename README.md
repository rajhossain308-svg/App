# আড্ডা রুম (Adda Room) — Flutter Live Audio Room App

এটি **আড্ডা রুম** লাইভ অডিও চ্যাট রুমের সম্পূর্ণ Flutter সোর্স কোড। এতে রয়েছে:
- হোম / লবি স্ক্রিন (রুম সার্চ, ক্যাটাগরি ফিল্টার, নতুন রুম খোলা, প্রোফাইল নাম পরিবর্তন)
- লাইভ অডিও রুম স্ক্রিন (৮টি স্পিকার সিট, কথা বলার গ্লোয়িং অ্যানিমেশন, সিটে ওঠা/নামা)
- হোস্ট কন্ট্রোল (অন্য স্পিকারকে মিউট/আনমিউট করা, সিট থেকে নামানো)
- মাইক মিউট/আনমিউট, হাত তোলা (Raise Hand), ফ্লোটিং ইমোজি রিঅ্যাকশন ও লাইভ চ্যাট
- অটোমেটিক APK বিল্ডের জন্য GitHub Actions ওয়ার্কফ্লো (`.github/workflows/build_apk.yml`)

## কীভাবে `.apk` বানাবেন?

### উপায় ১: পিসিতে Flutter বা Claude Code দিয়ে
```bash
flutter create . --project-name adda_room --platforms android
flutter pub get
flutter build apk --release
```
APK ফাইল পাবেন: `build/app/outputs/flutter-apk/app-release.apk`

### উপায় ২: GitHub Actions দিয়ে (পিসি ছাড়াই)
1. GitHub-এ নতুন একটি রিপোজিটরি খুলে এই `.zip`-এর ফাইলগুলো আপলোড করুন।
2. **Actions** ট্যাবে গিয়ে `Build Android APK` রান করুন (অটোমেটিকও রান হবে)।
3. বিল্ড শেষ হলে `adda-room-release-apk` ডাউনলোড করে ফোনে ইনস্টল করুন।

### উপায় ৩: FlutLab (অনলাইন Flutter IDE)
[flutlab.io](https://flutlab.io/)-এ নতুন প্রজেক্ট খুলে `lib/` ও `pubspec.yaml` ফাইলগুলো পেস্ট করে **Build Android** দিন।

## আসল মাল্টি-ইউজার লাইভ অডিও যুক্ত করতে
এই ভার্সনে লোকাল ডামি ডেটা দিয়ে সব ফিচার চালু আছে। আসল মাল্টি-ইউজার ভয়েস কলের জন্য পরবর্তী ধাপে যুক্ত করুন:
1. **Firebase Auth + Cloud Firestore** (লগইন, রুম লিস্ট, সিট স্টেট ও লাইভ চ্যাট)
2. **ZegoCloud Voice Room SDK** অথবা **Agora RTC Engine** (রিয়েল-টাইম অডিও স্ট্রিমিং)
