#import "../../course/theme.typ": *

#let breakout-phase2-gui-page() = [
  = رابط کاربری گرافیکی

  رابط گرافیکی را با یکی از بسترهای مجاز و سازگار با محیط درس پیاده‌سازی کنید. مسیر رسمی درس #en[Swing] همراه #en[ACM] است؛ اما اگر با گزینه‌های دیگر زیر راحت‌ترید، مانند فاز اول مجازند — فقط یادتان باشد در صورت انتخاب مسیر غیررسمی، وابستگی‌ها و روش اجرا را در #code-inline("README.md") توضیح دهید. مستقل از کتابخانهٔ انتخابی، معماری مدل-نما-کنترل‌گر و جدایی منطق از رسم همچنان شرط اصلی است.

  #course-card([مسیر رسمی: #en[Swing] با #en[ACM]], colors.blue, tag: [نسخهٔ جاوا: #en[11 LTS]])[
    از کلاس‌های #code-inline("acm.program.GraphicsProgram") و #code-inline("acm.graphics.*") استفاده کنید و فایل #code-inline("acm.jar") را در #en[classpath] قرار دهید.
  ]

  #course-card([#en[Swing] خالص], colors.ink, tag: [نسخهٔ جاوا: #en[11–21]])[
    بدون #en[ACM]، با #code-inline("JPanel")، #code-inline("Timer") و نقاشی دستی کار کنید. بافر دوگانه را خودتان مدیریت می‌کنید.
  ]

  #course-card([#en[JavaFX]], diagram.controller, tag: [نسخهٔ جاوا: #en[17] یا #en[21]])[
    از #code-inline("Canvas") یا #code-inline("Pane") استفاده کنید. ماژول‌های #en[JavaFX] باید جداگانه به پروژه اضافه شوند.
  ]

  #course-card([#en[Processing]], diagram.warning-deep, tag: [نسخهٔ جاوا: #en[17]])[
    از حالت #en[Java] با #code-inline("setup") و #code-inline("draw") استفاده کنید و معماری مدل-نما-کنترل‌گر را جداگانه رعایت کنید.
  ]

  نسخه‌های جاوا و گزینه‌ها مطابق بسترهای معرفی‌شده در فاز اول هستند. برای #en[JavaFX]، ماژول‌ها باید جداگانه به پروژه اضافه شوند. مطابق توضیح فاز اول، #en[Java 8] نیز با همان #code-inline("acm.jar") در بسیاری از محیط‌های درس قابل اجراست.

  == ثبات رفتار فیزیکی هستهٔ فاز اول

  - سرعت افقی سکو باید ثابت و برابر ۸ پیکسل در هر تیک باشد. با نگه‌داشتن کلید چپ یا راست، سکو در هر تیک همین مقدار جابه‌جا می‌شود. شتاب‌گیری، کاهش تدریجی سرعت یا تغییر سرعت بر اساس مدت فشردن کلید در نظر گرفته نمی‌شود. حرکت در بازهٔ مجاز صفحه محدود می‌شود.
  - پاورآپ #code-inline("LongPaddle") فقط عرض سکو را تغییر می‌دهد و سرعت حرکت آن را تغییر نمی‌دهد. این رفتار باید با فاز اول یکسان بماند.
  - کنترل‌های چپ و راست، #code-inline("Space") برای پرتاب توپ در وضعیت #code-inline("READY")، #code-inline("P") یا #code-inline("Esc") برای توقف و #code-inline("R") برای شروع مجدد حفظ شوند.

  == حلقهٔ بازی: تیک منطقی و فریم تصویر — اختیاری

  اگر مثل فاز اول در #en[ACM] یا یک #code-inline("Timer") در #en[Swing] با هر فراخوانی ۶۰ هرتزی هم منطق را به‌روز می‌کنید و هم تصویر را می‌کشید، کاملاً قابل قبول است.

  اما اگر دوست دارید سرعت فیزیک روی سیستم‌های کندتر هم ثابت بماند، می‌توانید به‌صورت اختیاری نرخ به‌روزرسانی منطق#footnote[#en[TPS: Ticks Per Second]]، یعنی ۶۰ تیک در ثانیه، را از نرخ رسم تصویر#footnote[#en[FPS: Frames Per Second]] با یک گام زمانی ثابت#footnote[#en[Fixed Timestep]] جدا کنید:

  #block(breakable: false)[
  ```java
  final long TICK_NANOS = 1_000_000_000L / 60;
  final long MAX_DELTA = 5 * TICK_NANOS;
  long previous = System.nanoTime(), lag = 0;
  // running must be volatile when stopped from the EDT
  while (running) {
      long now = System.nanoTime();
      lag += Math.min(Math.max(0L, now - previous), MAX_DELTA);
      previous = now;
      if (lag >= TICK_NANOS) {
          try {
              SwingUtilities.invokeAndWait(() -> {
                  while (lag >= TICK_NANOS && running) {
                      engine.update();
                      lag -= TICK_NANOS;
                  }
                  view.repaint();
              });
          } catch (InterruptedException e) {
              Thread.currentThread().interrupt();
              break;
          } catch (InvocationTargetException e) {
              throw new RuntimeException(e.getCause());
          }
      }
      long sleepMs = Math.max(1L, (TICK_NANOS - lag) / 1_000_000L);
      try {
          Thread.sleep(sleepMs);
      } catch (InterruptedException e) {
          Thread.currentThread().interrupt();
          break;
      }
  }
  ```
  ]

  توجه کنید که در #en[Swing] به‌روزرسانی و رسم باید در رشتهٔ #en[EDT] انجام شود (مانند نمونهٔ بالا با #code-inline("invokeAndWait") برای جلوگیری از انباشته‌شدن تیک‌ها در صف، یا با #code-inline("javax.swing.Timer")) تا تداخل هم‌زمانی رخ ندهد. در صورت نمایش پنجرهٔ خطای مسدودکننده روی #en[EDT]، حلقهٔ پس‌زمینه را متوقف کنید یا از #code-inline("javax.swing.Timer") استفاده کنید.

  == ثبات هندسهٔ هسته

  مشخصات هندسی پایهٔ فاز اول حفظ می‌شوند، مگر در مواردی که این سند صراحتاً اجازهٔ تنظیم داده‌محور می‌دهد:

  - بوم ۸۰۰ × ۶۰۰ پیکسل با نرخ ۶۰ هرتز.
  - شبکهٔ پیش‌فرض آجرها ۵ × ۸ با ۴۰ خانه، ابعاد هر آجر ۸۵ × ۲۵ پیکسل و فاصلهٔ ۶ پیکسل.
  - سکو با ابعاد پایهٔ ۱۰۰ × ۱۵ پیکسل در #code-inline("y = 545") و بازهٔ افقی #code-inline("[0, 800 - width]") (در عرض پایه، #code-inline("[0, 700]")).
  - توپ با شعاع ۸ پیکسل.

  سرعت اولیهٔ توپ برخلاف فاز اول، در فاز دوم ثابت و سراسری نیست. این سرعت باید از مقدار #code-inline("ballSpeed") هر مرحله در #en[JSON] خوانده شود؛ پس سرعت می‌تواند بین مرحله‌ها متفاوت باشد، در حالی که نرخ به‌روزرسانی ۶۰ هرتز و شعاع توپ ثابت می‌ماند. مقاومت اولیهٔ آجرها، نوع آن‌ها و چیدمان مرحله نیز از داده‌های #en[JSON] تعیین می‌شوند.

  == شماتیک‌های بصری نمونه

  #course-card("نمای ۱: منوی اصلی", colors.blue, tag: code-inline("MAIN_MENU"))[
    - عنوان: #en[PHASE 2 — BREAKOUT]
    - نام بازیکن فعلی: #code-inline("Player_1")، قابل ویرایش
    - دکمه‌ها:
      - شروع بازی جدید با برچسب #en[New Game]
      - ادامهٔ بازی ذخیره‌شده با برچسب #en[Load Game]
      - انتخاب مرحله با برچسب #en[Select Level] از میان مراحل بارگذاری‌شده
      - آمار و جدول ۱۰ رکورد برتر مرحلهٔ انتخاب‌شده با برچسب #en[Stats & Leaderboard]
      - خروج با برچسب #en[Exit]
  ]

  #course-card("نمای ۲: صفحهٔ اجرای بازی و تفکیک آجرها", colors.ink, tag: code-inline("RUNNING"))[
    - نمایش پاورآپ‌ها
    - جان‌ها: ۳
    - امتیاز: ۵۰۰
    - بالاترین رکورد، مانند نوار وضعیت فاز اول
    - مرحله: ۲ از ۳ (رتبهٔ مرحلهٔ جاری در فهرست مرتب‌شدهٔ مراحل)
    - آجرها با نمایش نوع و مقاومت: آجر ساده، آجر چندضربه‌ای با مقاومت ۲ یا ۳، و آجر انفجاری با نماد #code-inline("*")
    - سکوی بازیکن، توپ در حال حرکت و پاورآپ در حال سقوط
    - راهنما: کلیدهای چپ و راست برای حرکت سکو، کلید #code-inline("P") یا #code-inline("Esc") برای توقف بازی
  ]

  #course-card("نمای ۳: پنجره‌های توقف و پایان مرحله", diagram.controller)[
    - *وضعیت #code-inline("PAUSED"):* بازی متوقف شده است؛ وضعیت بازی و تایمر پاورآپ‌ها متوقف شده‌اند. دکمه‌ها: #en[Resume]، #en[Save Game] و #en[Main Menu].
    - *وضعیت #code-inline("LEVEL_COMPLETED"):* مرحله تکمیل شده است؛ امتیاز مرحله: ۲۴۰۰؛ آجرهای تخریب‌شده: ۲۴. دکمه‌ها: #en[Next Level] (در مرحلهٔ آخر برای رفتن به #code-inline("VICTORY")، مانند #en[Finish]) و #en[Main Menu].
  ]

  == محدودیت‌ها و شرایط خاص رابط کاربری

  - *ایمنی در رابط گرافیکی:* در صورت انتخاب #en[Swing]، تمام به‌روزرسانی‌های اجزای آن باید در رشتهٔ رویدادهای گرافیکی#footnote[#en[EDT: Event Dispatch Thread]] انجام شوند. در #en[JavaFX] باید از #en[JavaFX Application Thread] و در #en[Processing] از چرخهٔ رسم و اجرای خود کتابخانه پیروی شود.
  - *عدم پیچیدگی گرافیکی:* استفاده از اشکال ساده هندسی و #en[API] رسم بستر انتخابی کافی است. انیمیشن‌های سنگین یا طراحی گرافیکی حرفه‌ای الزامی نیست.
  - *جدایی رابط از منطق:* کلاس‌های پنل و پنجره تنها مسئول نمایش وضعیت فعلی و ارسال ورودی کاربر به کنترل‌گر یا موتور بازی هستند و نباید منطق برخورد یا محاسبهٔ امتیاز را داخل آن‌ها نوشت.
]
