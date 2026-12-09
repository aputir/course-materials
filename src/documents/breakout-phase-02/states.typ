#import "../../course/theme.typ": *

// One state node in the flow diagram.
#let state-node(name, sub, clr, bg) = block(
  fill: bg, stroke: 1.1pt + clr, radius: 4pt, inset: (x: 4pt, y: 6pt), width: 100%, breakable: false,
)[
  #set align(center)
  #text(weight: "bold", size: 7.5pt, fill: clr)[#code-inline(name)] \
  #v(2pt)
  #text(dir: rtl, size: 6.5pt, fill: diagram.text-body)[#sub]
]
#let flow-arrow(label, clr: diagram.info-strong, glyph: $arrow.r$) = align(center + horizon)[
  #text(size: 11pt, fill: clr)[#glyph] \
  #v(1pt)
  #text(dir: rtl, size: 6pt, fill: clr, weight: "bold")[#label]
]

#let breakout-phase2-state-diagram() = align(center)[
  #block(fill: diagram.surface, stroke: 0.8pt + colors.blue.lighten(40%), radius: 4pt, inset: (x: 8pt, y: 10pt), width: 100%, breakable: false)[
    #set text(dir: ltr)
    #grid(
      columns: (1.15fr, 0.72fr, 1.15fr, 0.78fr, 1.15fr, 0.72fr, 1.15fr),
      row-gutter: 8pt,
      align: center + horizon,
      [], [], [], [],
      state-node("PAUSED", [توقف و ذخیره], diagram.warning, diagram.warning-tint), [], [],
      [], [], [], [],
      flow-arrow([#code-inline("P") یا #code-inline("Esc")], clr: diagram.warning, glyph: $arrow.t.b$), [], [],
      state-node("MAIN_MENU", [منو و مراحل], diagram.info, diagram.info-tint),
      flow-arrow([شروع]),
      state-node("READY", [توپ روی سکو], diagram.info, diagram.info-tint),
      flow-arrow([#code-inline("Space") و باخت توپ], glyph: $arrow.r.l$),
      state-node("RUNNING", [حلقهٔ ۶۰ هرتز], diagram.info-strong, diagram.info-wash),
      flow-arrow([تکمیل مرحله], clr: diagram.success),
      state-node("LEVEL_COMPLETED", [پایان مرحله], diagram.success, diagram.success-tint),
      [], [], [], [],
      flow-arrow([اتمام جان‌ها], clr: diagram.danger, glyph: $arrow.b$), [],
      flow-arrow([آخرین مرحله], clr: diagram.success, glyph: $arrow.b$),
      [], [], [], [],
      state-node("GAME_OVER", [باخت بازی], diagram.danger, diagram.danger-tint), [],
      state-node("VICTORY", [پیروزی کامل], diagram.success, diagram.success-tint),
    )
  ]
]

#let breakout-phase2-states-page() = [
  = مدیریت وضعیت بازی

  وقتی منو، توقف و پایان مرحله به بازی اضافه می‌شوند، مدیریت وضعیت با چند متغیر بولین پراکنده خیلی زود از دست درمی‌رود. پنج وضعیت فاز اول — #code-inline("READY")، #code-inline("RUNNING")، #code-inline("PAUSED")، #code-inline("GAME_OVER") و #code-inline("VICTORY") — با همان نام‌ها سر جایشان می‌مانند و دو وضعیت #code-inline("MAIN_MENU") و #code-inline("LEVEL_COMPLETED") به #code-inline("enum GameState") اضافه می‌شوند. این بخش را با الگوی #en[State] یا یک مدیر وضعیت مبتنی بر #code-inline("enum") پیاده‌سازی کنید.

  #breakout-phase2-state-diagram()

  نمودار بالا فقط مسیر اصلی را نشان می‌دهد. جدول انتقال انتهای این بخش، مرجع کامل و الزام‌آور همهٔ انتقال‌هاست. هر کارت زیر، یک وضعیت را توضیح می‌دهد و انتقال‌های خروجی آن را فهرست می‌کند.

  #course-card(code-inline("MAIN_MENU"), colors.blue, tag: [وضعیت تازهٔ فاز دوم])[
    صفحهٔ ورودی برنامه با دسترسی به شروع بازی جدید، انتخاب مرحله، بارگذاری بازی ذخیره‌شده، مشاهدهٔ آمار و امتیازهای برتر و خروج.

    *انتقال‌های خروجی:*
    - به #code-inline("READY") با بازی جدید (اولین مرحلهٔ موجود) یا انتخاب یک مرحله: مرحله از #en[JSON] بارگذاری می‌شود، امتیاز صفر و جان‌ها برابر مقدار اولیه می‌شوند و توپ روی سکو قرار می‌گیرد.
    - به #code-inline("PAUSED") با گزینهٔ بارگذاری بازی: وضعیت ذخیره‌شده بازیابی می‌شود و بازی متوقف می‌ماند تا بازیکن با گزینهٔ ادامه به بازی برگردد. اگر فایل ذخیره وجود نداشته باشد، خراب باشد یا بازیکن ذخیره‌شده در پایگاه داده یافت نشود (و در خطای دسترسی پایگاه داده هنگام بارگذاری)، پیام مناسب نمایش داده می‌شود و بازی در #code-inline("MAIN_MENU") می‌ماند.
    - پایان برنامه با گزینهٔ خروج: پنجره و برنامه بسته می‌شوند.
  ]

  #course-card(code-inline("READY"), colors.blue, tag: [همان وضعیت فاز اول])[
    توپ روی مرکز سکو می‌ماند و همراه آن حرکت می‌کند. فقط ورودی سکو پردازش می‌شود.

    *انتقال‌های خروجی:*
    - به #code-inline("RUNNING") با فشردن #code-inline("Space"): پرتاب توپ و شروع شبیه‌سازی.
    - به #code-inline("PAUSED") با فشردن #code-inline("P") یا #code-inline("Esc").
    - به #code-inline("READY") با فشردن #code-inline("R"): بازی تازه از اولین مرحلهٔ موجود.
  ]

  #course-card(code-inline("RUNNING"), diagram.controller, tag: [همان وضعیت فاز اول])[
    اجرای فعال حلقهٔ بازی، حرکت توپ‌ها، سکو و پاورآپ‌های در حال سقوط، بررسی برخوردها و شمارش تایمر پاورآپ‌ها.

    *انتقال‌های خروجی:*
    - به #code-inline("PAUSED") با فشردن #code-inline("P") یا #code-inline("Esc"): توقف حلقهٔ فیزیک و تایمر پاورآپ‌ها.
    - به #code-inline("READY") با خروج آخرین توپ از پایین صفحه، وقتی هنوز جان باقی مانده است: یک جان کم می‌شود، پاورآپ‌های فعال و در حال سقوط پاک‌سازی می‌شوند، عرض سکو به حالت استاندارد برمی‌گردد و توپ تازه روی سکو قرار می‌گیرد.
    - به #code-inline("GAME_OVER") با خروج آخرین توپ و صفر شدن جان‌ها.
    - به #code-inline("LEVEL_COMPLETED") با نابودی تمام آجرهای مرحله، پس از پایان کامل پردازش انفجارها.
    - به #code-inline("READY") با فشردن #code-inline("R"): بازی تازه از اولین مرحلهٔ موجود.
  ]

  #course-card(code-inline("PAUSED"), colors.ink, tag: [همان وضعیت فاز اول])[
    توقف موقت بازی با حفظ کامل وضعیت جاری، همراه با گزینه‌های ادامهٔ بازی، ذخیرهٔ بازی و بازگشت به منوی اصلی.

    *انتقال‌های خروجی:*
    - به وضعیت پیش از توقف، یعنی #code-inline("READY") یا #code-inline("RUNNING")، با انتخاب ادامه یا فشردن #code-inline("P") یا #code-inline("Esc"): ادامهٔ دقیق بازی و تایمرها از همان لحظهٔ توقف. برای بازی بارگذاری‌شده، وضعیت پیش از توقف از فایل ذخیره خوانده می‌شود.
    - در همین وضعیت با گزینهٔ ذخیره یا کلید #code-inline("S"): فایل ذخیره نوشته می‌شود و بازی در #code-inline("PAUSED") می‌ماند.
    - به #code-inline("READY") با فشردن #code-inline("R"): بازی تازه از اولین مرحلهٔ موجود.
    - به #code-inline("MAIN_MENU") با انتخاب بازگشت به منو: رهاسازی منابع جلسهٔ جاری. پیشرفت ذخیره‌نشده از بین می‌رود.
  ]

  #course-card(code-inline("LEVEL_COMPLETED"), colors.blue, tag: [وضعیت تازهٔ فاز دوم])[
    نمایش پایان موفق مرحله، امتیاز کسب‌شده در همان مرحله و گزینه‌های ادامه یا بازگشت به منو. هنگام ورود به این وضعیت، رکورد همان مرحله در پایگاه داده ثبت، آمار بازیکن به‌روز و در صورت برتری امتیاز کل، #code-inline("HighScoreStorage") به‌روز می‌شود. این قاعده برای مرحلهٔ آخر هم برقرار است؛ پس مرحلهٔ آخر هم پیش از #code-inline("VICTORY") از این وضعیت عبور می‌کند.

    *انتقال‌های خروجی:*
    - به #code-inline("READY") با گزینهٔ ادامه، اگر مرحلهٔ بعدی وجود داشته باشد: بارگذاری مرحلهٔ بعدی با حفظ امتیاز کل و جان‌های بازیکن. پاورآپ‌های فعال و توپ‌های اضافه حذف می‌شوند و عرض سکو به مقدار اولیه برمی‌گردد.
    - به #code-inline("VICTORY") با گزینهٔ ادامه، اگر مرحلهٔ تکمیل‌شده آخرین مرحله باشد.
    - به #code-inline("MAIN_MENU") با انتخاب بازگشت به منو.
  ]

  #course-card(code-inline("GAME_OVER"), diagram.warning-deep, tag: [همان وضعیت فاز اول])[
    پایان بازی پس از صفر شدن جان‌ها، نمایش امتیاز نهایی و گزینه‌های شروع مجدد یا بازگشت به منو. تعداد آجرهای شکسته‌شدهٔ مرحلهٔ جاری به آمار بازیکن در جدول #code-inline("players") اضافه می‌شود و اگر امتیاز کل از بالاترین رکورد بیشتر باشد، از طریق #code-inline("HighScoreStorage") ذخیره می‌شود.

    *انتقال‌های خروجی:*
    - به #code-inline("READY") با انتخاب شروع مجدد یا کلید #code-inline("R"): بازی تازه از مرحلهٔ اول، با امتیاز صفر و جان‌های اولیه.
    - به #code-inline("MAIN_MENU") با انتخاب بازگشت به منو: نمایش منوی اصلی بدون باقی ماندن وضعیت ناقص قبلی.
  ]

  #course-card(code-inline("VICTORY"), diagram.controller, tag: [همان وضعیت فاز اول، این بار برای پایان همهٔ مراحل])[
    پس از تکمیل آخرین مرحله فعال می‌شود. پیام تبریک، امتیاز کل و آمار بازی نمایش داده می‌شود (بالاترین رکورد پیش‌تر هنگام ورود به #code-inline("LEVEL_COMPLETED") از طریق #code-inline("HighScoreStorage") بررسی و ذخیره شده است).

    *انتقال‌های خروجی:*
    - به #code-inline("MAIN_MENU") با انتخاب بازگشت به منو.
    - به #code-inline("READY") با انتخاب بازی تازه یا کلید #code-inline("R"): بازی تازه از مرحلهٔ اول، با امتیاز صفر و جان‌های اولیه.
  ]

  == جدول انتقال وضعیت‌ها

  هر تغییر وضعیتی که در این جدول نیامده مجاز نیست. ورودی‌هایی که تغییر وضعیت ایجاد نمی‌کنند — مانند حرکت سکو در #code-inline("READY") و #code-inline("RUNNING") یا انتخاب پروفایل و مشاهدهٔ جدول امتیازها در #code-inline("MAIN_MENU") — در وضعیت مجاز خودشان پردازش می‌شوند، و سایر ورودی‌ها نادیده گرفته می‌شوند.

  #{
    set text(size: 0.85em)
    let s(x) = code-inline(x)
    table(
      columns: (1.05fr, 1.6fr, 1.05fr, 2.3fr),
      inset: (x: 6pt, y: 4.5pt),
      align: (center + horizon, right + horizon, center + horizon, right + horizon),
      table.header([*مبدأ*], [*ورودی یا رویداد*], [*مقصد*], [*اثر*]),
      s("MAIN_MENU"), [بازی جدید یا انتخاب مرحله، فایل معتبر], s("READY"), [بارگذاری مرحله، امتیاز صفر، جان‌های اولیه],
      s("MAIN_MENU"), [بازی جدید یا انتخاب مرحله، فایل نامعتبر], s("MAIN_MENU"), [نمایش پیام خطا],
      s("MAIN_MENU"), [بارگذاری بازی، فایل و بازیکن معتبر], s("PAUSED"), [بازیابی وضعیت ذخیره‌شده],
      s("MAIN_MENU"), [بارگذاری بازی، فایل خراب یا بازیکن ناموجود], s("MAIN_MENU"), [نمایش پیام خطا],
      s("MAIN_MENU"), [خروج], [پایان برنامه], [بستن پنجره و خروج از برنامه],
      s("READY"), [#s("Space")], s("RUNNING"), [پرتاب توپ],
      s("READY"), [#s("P") یا #s("Esc")], s("PAUSED"), [ثبت #s("READY") به‌عنوان وضعیت پیش از توقف],
      s("RUNNING"), [#s("P") یا #s("Esc")], s("PAUSED"), [توقف فیزیک، تایمر پاورآپ‌ها و زمان فعال],
      s("RUNNING"), [خروج آخرین توپ، جان باقی است], s("READY"), [کسر یک جان، پاک‌سازی پاورآپ‌ها، توپ تازه روی سکو],
      s("RUNNING"), [خروج آخرین توپ، جان صفر است], s("GAME_OVER"), [افزودن #s("bricks_broken") و ثبت بالاترین رکورد],
      s("RUNNING"), [نابودی همهٔ آجرهای تخریب‌پذیر پس از پایان انفجارها], s("LEVEL_COMPLETED"), [ثبت رکورد مرحله و آمار در تراکنش؛ به‌روزرسانی #s("high_score")],
      s("PAUSED"), [ادامه، #s("P") یا #s("Esc")], [وضعیت پیش از توقف], [ادامهٔ تایمرها از همان لحظه],
      s("PAUSED"), [ذخیرهٔ بازی یا کلید #s("S")], s("PAUSED"), [نوشتن #s("saves/savegame.ser")],
      s("PAUSED"), [بازگشت به منو], s("MAIN_MENU"), [پیشرفت ذخیره‌نشده از بین می‌رود],
      s("LEVEL_COMPLETED"), [ادامه، مرحلهٔ بعدی معتبر], s("READY"), [مرحلهٔ بعد، حفظ امتیاز و جان، حذف پاورآپ‌ها],
      s("LEVEL_COMPLETED"), [ادامه، خطا در بارگذاری مرحلهٔ بعد], s("LEVEL_COMPLETED"), [نمایش پیام خطا],
      s("LEVEL_COMPLETED"), [ادامه، آخرین مرحله], s("VICTORY"), [نمایش پیام تبریک و آمار نهایی],
      s("LEVEL_COMPLETED"), [بازگشت به منو], s("MAIN_MENU"), [—],
      s("GAME_OVER"), [شروع مجدد یا #s("R")], s("READY"), [بازی تازه از اولین مرحلهٔ موجود],
      s("GAME_OVER"), [بازگشت به منو], s("MAIN_MENU"), [—],
      s("VICTORY"), [بازی تازه یا #s("R")], s("READY"), [بازی تازه از اولین مرحلهٔ موجود],
      s("VICTORY"), [بازگشت به منو], s("MAIN_MENU"), [—],
      [#s("READY") \ #s("RUNNING") \ #s("PAUSED")], [#s("R")], s("READY"), [بازی تازه از اولین مرحلهٔ موجود],
    )
  }

  == محدودیت‌ها و شرایط خاص

  - *سیاست شروع مجدد:* کلید #code-inline("R") و گزینهٔ شروع مجدد همیشه یک بازی تازه از *اولین مرحلهٔ موجود* (کمترین #code-inline("levelId")) شروع می‌کنند، حتی اگر بازی جاری از مرحلهٔ دیگری شروع شده باشد. امتیاز جاری، جان‌ها، آجرها و پاورآپ‌ها ریست می‌شوند و بالاترین رکورد باقی می‌ماند. برای تکرار یک مرحلهٔ خاص، بازیکن آن مرحله را از منوی اصلی انتخاب می‌کند.
  - *کلید #code-inline("R") مانند فاز اول:* کلید #code-inline("R") در وضعیت‌های #code-inline("READY")، #code-inline("RUNNING")، #code-inline("PAUSED")، #code-inline("GAME_OVER") و #code-inline("VICTORY") کار می‌کند. در #code-inline("MAIN_MENU") و #code-inline("LEVEL_COMPLETED") این کلید نادیده گرفته می‌شود.
  - *ثبت رکورد مرحله:* ورود به وضعیت #code-inline("GAME_OVER") به‌تنهایی موجب ثبت رکورد مرحله‌ای نمی‌شود؛ رکورد مرحله فقط هنگام تکمیل واقعی و موفق همان مرحله، یعنی ورود به #code-inline("LEVEL_COMPLETED")، ثبت می‌شود.
  - *غیرفعال بودن فیزیک:* فیزیک و برخوردها فقط در #code-inline("RUNNING") اجرا می‌شوند. در #code-inline("READY") فقط سکو و توپِ چسبیده به آن به‌روز می‌شوند و در سایر وضعیت‌ها ورودی حرکت سکو نیز غیرفعال است.
]
