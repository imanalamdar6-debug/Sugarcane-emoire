# امپراتوری نیشکر | نمونهٔ اول

نسخهٔ مستقل و آزمایشی یک زمین، بدون وابستگی رسمی. برای گوشی اندرویدی با پردازندهٔ آرم، فایل APK آزمایشی را باز و نصب کنید. بازی افقی و آفلاین است.

روی «شروع کشت» بزنید. پایین سمت راست هدف و پایین سمت چپ دکمهٔ انجام کار قرار دارد. برای دیدن جزئیات از دکمه‌های مثبت و منفی و کشیدن زمین با انگشت استفاده کنید. حرکت تراکتور پس از فرمان حمل خودکار است. نخستین فروش ۱۲۰ سکه درآمد دارد. پمپ ۸۰ سکه‌ای زمان آبیاری را از ۶ به ۳ ثانیه کاهش می‌دهد.

هر مرحله پس از تکمیل ذخیره می‌شود. در صورت خروج وسط کار همان مرحله را دوباره آغاز کنید. پاک کردن داده‌های برنامه پیشرفت را حذف می‌کند.

برای اجرای پروژه در ویرایشگر گودوت ۴٫۷٫۲ اندروید، فایل زیپ را در پوشه‌ای قابل نوشتن استخراج کنید. از بخش Import فایل project.godot را انتخاب کنید و پس از ورود منابع دکمهٔ اجرای پروژه را بزنید.

## Reproduce

Godot 4.7.2 stable, Compatibility. Import project.godot and press F5. Linux checks from this folder, with a writable home and fresh test data directory:

```sh
godot --headless --editor --quit
godot --headless --quit-after 120
XDG_DATA_HOME="$(mktemp -d)" godot --headless -s tests/play.gd -- isolated
```

Look for PASS and check the log for errors. Omit --headless on a desktop to capture frames in the isolated user data directory. The test injects touchscreen events on desktop and equivalent mouse clicks in headless mode at 1280 × 720, advances simulation time, and reloads the configured main scene around sale and upgrade. Test saves use test.dat. Normal saves use user://farm.dat.

Configure Java and Android SDK paths in Editor Settings. This debug build used OpenJDK 21, Android platform-tools, build-tools 35.0.0 and the Godot 4.7.2 official android_debug.apk template. Use a local debug key outside the project. Non-Gradle export:

```sh
godot --headless --export-debug Android ../Harvest.apk
apksigner verify --verbose ../Harvest.apk
```

API 24+, ARM64 and ARMv7, landscape. A local debug signature differs between build machines. No phone or emulator was used for the desktop checks.

Original project art consists of the illustrated delta and cane textures and runtime drawing in Landscape.gd. Unmodified Noto Sans Arabic Bold is distributed under SIL OFL 1.1 in FONT-LICENSE.txt. See GODOT-LICENSE.txt for engine notices.
