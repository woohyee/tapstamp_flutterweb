# TapandStamp NFC Loading Speed Test

Flutter Web app to test NFC tap response and initial loading speed for both iOS and Android devices.

## Features

- **iOS Support**: NFC tags with URL records (iOS 13+, Safari)
- **Android Support**: Web NFC API (Chrome 89+)
- **Continuous Tapping**: Track multiple consecutive NFC taps
- **Loading Performance**: Monitor app initialization speed

---

## Quick Start

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Run Development Server (Desktop Testing)

```bash
flutter run -d chrome
```

**Note**: For mobile NFC testing, you must deploy to HTTPS. See "Deploy to HTTPS" section below.

### 3. Deploy for Mobile Testing (Vercel)

```bash
# Install Vercel CLI (once)
npm install -g vercel

# Build and deploy
flutter build web --release
cd build/web
vercel --prod
```

Use the generated HTTPS URL on your phone!

---

## NFC Tag Setup

### For iPhone (iOS 13+)

iPhone uses **URL-based NFC** - the tag opens a URL in Safari automatically when tapped.

#### Required NFC Tag Format:
- **Type**: NDEF (NFC Data Exchange Format)
- **Record Type**: URI (URL)
- **URL Format**: `https://your-domain.com/?nfc=UNIQUE_TAG_ID`

#### Example:
```
https://your-app.web.app/?nfc=TAG001
https://your-app.web.app/?nfc=TAG002
https://your-app.web.app/?nfc=CUSTOMER_12345
```

#### How to Write NFC Tags for iPhone:

1. **Using NFC Tools App** (iOS):
   - Download "NFC Tools" from App Store
   - Go to "Write" tab
   - Add a record → "URL/URI"
   - Enter: `https://your-domain.com/?nfc=TAG001`
   - Write to your NFC tag

2. **Using Android Phone**:
   - Download "NFC Tools" from Play Store
   - Write → Add record → "URL/URI"
   - Enter the URL with unique ID
   - Write to tag

#### Testing on iPhone:
1. Open Safari (not Chrome or other browsers)
2. Hold your iPhone near the NFC tag
3. A notification will appear at the top
4. Tap the notification to open the URL
5. The app will automatically detect and log the tap

**Note**: Background NFC reading requires iPhone XS or newer. Older models need to trigger NFC from Control Center.

---

### For Android (Chrome 89+)

Android uses **Web NFC API** for direct NFC tag reading in the browser.

#### Option 1: Any NFC Tag (Recommended)
You can use any writable NFC tag. The app will read the tag's **serial number** automatically.

**Steps**:
1. Open the app in Chrome
2. Tap "Start NFC Scanning"
3. Grant NFC permission
4. Tap your NFC tag
5. The app reads the tag's unique ID

#### Option 2: NDEF Record with Text/URL
You can also write NDEF records, but it's not required.

**Using NFC Tools** (Android):
- Write → Add record → "Text" or "URL"
- Enter any identifier
- Write to tag

---

## Browser Requirements

### iOS
- ✅ Safari 13+ (iOS 13+)
- ❌ Chrome/Firefox (NFC not supported in third-party browsers on iOS)
- ℹ️ Must use **HTTPS** (or localhost for testing)

### Android
- ✅ Chrome 89+
- ❌ Firefox/Samsung Internet (Web NFC API not supported)
- ℹ️ Must use **HTTPS** (or localhost for testing)

---

## Deploy to HTTPS (Required for Mobile Testing)

### Vercel (Easiest - Recommended)

```bash
# 1. Install Vercel CLI (once)
npm install -g vercel

# 2. Build Flutter app
flutter build web --release

# 3. Deploy (automatic setup on first run)
cd build/web
vercel --prod
```

**That's it!** Vercel automatically:
- Creates a new project (first time)
- Generates HTTPS URL: `https://your-project.vercel.app`
- Sets up custom domain if you want

**Quick redeploy after changes:**
```bash
flutter build web --release && cd build/web && vercel --prod && cd ../..
```

### Alternative: Firebase Hosting

```bash
# 1. Install Firebase CLI
npm install -g firebase-tools

# 2. Login and initialize (once)
firebase login
firebase init hosting
# Public directory: build/web
# Single-page app: Yes

# 3. Build and deploy
flutter build web --release
firebase deploy --only hosting
```

Your app will be available at: `https://your-project.web.app`

---

## How It Works

### iOS Flow:
1. User taps NFC tag encoded with URL
2. iOS automatically opens Safari with the URL
3. App reads URL parameter `?nfc=TAG_ID`
4. Records the tap with timestamp
5. URL is cleaned (ready for next tap)

### Android Flow:
1. User opens app and grants NFC permission
2. App starts listening for NFC tags
3. User taps NFC tag
4. Web NFC API reads tag serial number
5. Records the tap with timestamp

---

## Performance Testing

### What to Monitor:

1. **Initial Load Time**:
   - Check browser console: "Flutter first frame rendered in: XXX ms"
   - Typical range: 1-3 seconds (first load), 0.5-1 second (cached)

2. **Tap Response Time**:
   - iOS: Time from NFC notification to app opening
   - Android: Time from physical tap to on-screen update

3. **Consecutive Taps**:
   - Test rapid tapping (e.g., 10 taps in a row)
   - Check if app remains responsive

### Tips for Faster Loading:

1. **Enable Web Renderer**:
   ```bash
   flutter build web --web-renderer canvaskit  # Better performance
   # or
   flutter build web --web-renderer html  # Smaller bundle
   ```

2. **Code Splitting**: Use deferred loading for large features

3. **Optimize Assets**: Compress images, use WebP format

4. **Service Worker**: Caching (auto-generated by Flutter)

---

## Troubleshooting

### iPhone Issues:

**NFC not working**:
- Ensure iPhone XS or newer (or use Control Center on older models)
- Check that NFC is enabled (Settings → NFC)
- Tag must be NDEF-formatted with URI record
- Must use Safari (not Chrome)

**App doesn't open**:
- Verify URL is HTTPS (not HTTP)
- Check URL parameter format: `?nfc=XXX`
- Try clearing Safari cache

### Android Issues:

**"Web NFC API not supported"**:
- Use Chrome browser (not Firefox/Samsung Internet)
- Update Chrome to version 89 or higher
- Ensure HTTPS (or localhost)

**Permission denied**:
- Tap "Start NFC Scanning" button first
- Grant NFC permission when prompted
- Check that NFC is enabled in phone settings

**Tags not detected**:
- Hold phone steady near tag for 1-2 seconds
- Remove phone case (thick cases can block NFC)
- Try different tag positions

---

## Development Notes

### Tech Stack:
- Flutter Web 3.0+
- Dart 3.0+
- Web NFC API (Android)
- URL Parameters (iOS)

### Key Files:
- `lib/main.dart` - Main app with NFC logic
- `web/index.html` - HTML shell with performance tracking
- `web/manifest.json` - PWA configuration

### Privacy:
- No data is stored permanently
- No analytics or tracking
- All data stays in browser memory (cleared on refresh)

---

## Next Steps for Production

1. **Firebase Integration**: Connect to Firestore for real stamp tracking
2. **Authentication**: Add customer/merchant login
3. **Security**: Implement NFC tag signature verification
4. **UI Polish**: Match TapandStamp branding
5. **PWA**: Enable offline support and install prompts

---

## License

This is a test project for TapandStamp NFC loading speed evaluation.

---

## Support

For issues or questions, check:
- [Web NFC API Docs](https://developer.mozilla.org/en-US/docs/Web/API/Web_NFC_API)
- [Flutter Web Performance](https://docs.flutter.dev/perf/web-performance)
- [iOS NFC Background Reading](https://developer.apple.com/documentation/corenfc)
