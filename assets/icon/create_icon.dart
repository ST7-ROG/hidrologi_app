// Jalankan: dart run assets/icon/create_icon.dart
// Butuh package: image (dart pub global activate image)
// Atau gunakan tool online: https://icon.kitchen
// Upload SVG ini lalu download PNG 1024x1024

/*
Logo SVG HidroCalc:
<svg width="1024" height="1024" viewBox="0 0 1024 1024" fill="none" xmlns="http://www.w3.org/2000/svg">
  <rect width="1024" height="1024" fill="#1565C0"/>
  <rect width="1024" height="1024" rx="230" fill="#1565C0"/>
  <!-- Tetes air besar -->
  <path d="M512 200 C512 200 320 450 320 580 C320 686 406 760 512 760 C618 760 704 686 704 580 C704 450 512 200 512 200Z" fill="white" opacity="0.9"/>
  <!-- Gelombang dalam tetes -->
  <path d="M380 600 Q440 560 512 600 Q584 640 640 600" stroke="#1565C0" stroke-width="24" stroke-linecap="round" fill="none"/>
  <path d="M370 650 Q440 610 512 650 Q584 690 650 650" stroke="#1565C0" stroke-width="18" stroke-linecap="round" fill="none" opacity="0.5"/>
  <!-- Teks kecil -->
  <text x="512" y="870" font-family="sans-serif" font-weight="bold" font-size="96" fill="white" text-anchor="middle">HIDRO</text>
</svg>
*/
void main() {
  print('Gunakan SVG di atas, convert ke PNG 1024x1024');
  print('Simpan di assets/icon/app_icon.png');
  print('Lalu jalankan: flutter pub run flutter_launcher_icons');
}