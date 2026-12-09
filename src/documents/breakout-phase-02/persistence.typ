#import "../../course/theme.typ": *

#let breakout-phase2-persistence-page() = [
  = ذخیره‌سازی، بازیابی و پایگاه داده

  در دنیای واقعی، یک فرمت برای همه‌چیز مناسب نیست. در این پروژه با سه نیاز متفاوت روبه‌رو هستید: محتوایی که طراح مرحله بتواند به‌سادگی بخواند و ویرایش کند، داده‌های ماندگار بازیکنان که باید با هر بازی به‌روز و جست‌وجو شوند، و ذخیرهٔ فوری یک لحظهٔ زنده از بازی در میانهٔ اجرا. به همین دلیل سه فناوری ذخیره‌سازی با مسئولیت‌های جداگانه کنار هم قرار می‌گیرند:

  #course-card([#en[JSON]], colors.blue, tag: [محتوای بازی، فقط خواندنی])[
    - *موارد استفادهٔ دقیق در پروژه:*
      - تعریف ساختار مراحل
      - مشخصات پاورآپ‌ها
    - *ابزارها و فایل‌های پیشنهادی:* #en[Gson] یا #en[Jackson]؛ فایل‌های #code-inline("./levels/*.json") و #code-inline("./powerups.json") در مسیر اجرای برنامه (تا بدون نیاز به کامپایل مجدد قابل ویرایش باشند)
    - *دلیل انتخاب:* ساختاریافته، خوانا برای انسان، قابل ویرایش بدون تغییر کد و طراحی داده‌محور. برنامه این فایل‌ها را فقط می‌خواند و هرگز در آن‌ها نمی‌نویسد.
  ]

  #course-card([پایگاه دادهٔ #en[SQLite]], colors.ink, tag: [داده‌های ماندگار بازیکنان])[
    - *موارد استفادهٔ دقیق در پروژه:*
      - پروفایل و آمار بازیکنان
      - جدول امتیازهای مستقل برای هر مرحله
      - بالاترین رکورد کل بازی
    - *ابزارها و فایل‌های پیشنهادی:* #en[JDBC] با درایور #code-inline("org.xerial:sqlite-jdbc")؛ فایل #code-inline("data/breakout.db") با آدرس اتصال #code-inline("jdbc:sqlite:data/breakout.db")
    - *دلیل انتخاب:* پایگاه دادهٔ رابطه‌ای بدون سرور در یک فایل واحد، تراکنش برای به‌روزرسانی هم‌زمان چند جدول، و مرتب‌سازی و محدودسازی جدول امتیازها با یک پرس‌وجوی #en[SQL].
  ]

  #course-card([سریال‌سازی جاوا#footnote[#en[Java Serialization]]], diagram.controller, tag: [ذخیرهٔ وضعیت زنده])[
    - *موارد استفادهٔ دقیق در پروژه:* ذخیره و بازیابی کامل وضعیت زنده و جاری بازی، یعنی قابلیت ذخیره و بازیابی در میانهٔ اجرا.
    - *ابزارها و فایل‌های پیشنهادی:* #code-inline("ObjectOutputStream") و #code-inline("ObjectInputStream")؛ فایل #code-inline("saves/savegame.ser")
    - *دلیل انتخاب:* ثبت سریع و دقیق اشیای منطقی بازی شامل موقعیت‌ها، سرعت‌ها و تایمرهای فعال.
  ]

  == پایگاه دادهٔ #en[SQLite]

  تمام داده‌هایی که برنامه در طول اجرا می‌نویسد و باید بین اجراها باقی بمانند، به‌جز ذخیرهٔ وضعیت زنده، در یک فایل #en[SQLite] نگهداری می‌شوند. طرح حداقلی جدول‌ها به شکل زیر است. می‌توانید ستون یا جدول اضافه کنید، اما نام و معنای ستون‌های زیر را حفظ کنید.

  #block(breakable: false)[
  ```sql
  CREATE TABLE IF NOT EXISTS players (
    id               INTEGER PRIMARY KEY AUTOINCREMENT,
    name             TEXT    NOT NULL UNIQUE,
    games_played     INTEGER NOT NULL DEFAULT 0,
    levels_completed INTEGER NOT NULL DEFAULT 0,
    total_score      INTEGER NOT NULL DEFAULT 0,
    bricks_broken    INTEGER NOT NULL DEFAULT 0
  );
  ```
  ]

  #block(breakable: false)[
  ```sql
  CREATE TABLE IF NOT EXISTS level_results (
    id                     INTEGER PRIMARY KEY AUTOINCREMENT,
    player_id              INTEGER NOT NULL REFERENCES players(id),
    level_id               INTEGER NOT NULL,
    level_score            INTEGER NOT NULL,
    completion_duration_ms INTEGER NOT NULL,
    completed_at           TEXT    NOT NULL
  );
  ```
  ]

  #block(breakable: false)[
  ```sql
  CREATE TABLE IF NOT EXISTS high_score (
    id    INTEGER PRIMARY KEY CHECK (id = 1),
    score INTEGER NOT NULL
  );
  ```
  ]

  - *جدول #code-inline("high_score"):* در اولین اجرا این جدول خالی است؛ بنابراین #code-inline("loadHighScore()") در نبود رکورد مقدار #code-inline("0") برمی‌گرداند و #code-inline("saveHighScore(int score)") باید با دستور جایگزین‌شونده مانند #code-inline("INSERT OR REPLACE INTO high_score (id, score) VALUES (1, ?)") بنویسد، نه یک #code-inline("UPDATE") ساده. از آنجا که #code-inline("loadHighScore()") ممکن است در آغاز برنامه پیش از سایر مخزن‌ها صدا زده شود، #code-inline("SqliteScoreStorage") هم باید از وجود پوشهٔ #code-inline("data") و جدول #code-inline("high_score") مطمئن شود.
  - *ایجاد خودکار:* در اولین اجرا، اگر فایل پایگاه داده یا پوشهٔ #code-inline("data") وجود نداشته باشد، برنامه آن را می‌سازد و جدول‌ها را با #code-inline("CREATE TABLE IF NOT EXISTS") ایجاد می‌کند. پایگاه دادهٔ خالی، یعنی بدون بازیکن و بدون رکورد، یک وضعیت معتبر است.
  - *پرس‌وجوی پارامتری:* تمام پرس‌وجوها با #code-inline("PreparedStatement") و پارامتر #code-inline("?") نوشته می‌شوند. ساختن متن #en[SQL] با الحاق رشته‌ها، به‌ویژه با نام واردشده توسط بازیکن، ممنوع است.
  - *تراکنش:* ثبت رکورد یک مرحله و به‌روزرسانی آمار همان بازیکن در یک تراکنش انجام می‌شود تا هر دو با هم ثبت شوند یا هیچ‌کدام ثبت نشوند.
  - *کلید خارجی:* پس از باز کردن هر اتصال، دستور #code-inline("PRAGMA foreign_keys = ON") را اجرا کنید؛ #en[SQLite] به‌طور پیش‌فرض کلیدهای خارجی را بررسی نمی‌کند. قالب پیشنهادی برای #code-inline("completed_at") رشتهٔ استاندارد #en[ISO-8601] (مانند #code-inline("Instant.now().toString()")) است.
  - *مدیریت منابع:* در هر متد مخزن داده، #code-inline("Connection")، #code-inline("PreparedStatement") و #code-inline("ResultSet") را با #code-inline("try-with-resources") باز و بسته کنید تا نیاز به نگه‌داشتن اتصال باز در کل طول برنامه نباشد.
  - *لایهٔ دسترسی به داده:* کد #en[SQL] فقط در بستهٔ #code-inline("io") و در کلاس‌هایی مانند #code-inline("PlayerRepository")، #code-inline("LeaderboardRepository") و #code-inline("SqliteScoreStorage") قرار می‌گیرد. منطق بازی و رابط کاربری هیچ #code-inline("SQL") یا #code-inline("Connection") را مستقیم نمی‌بینند. از آنجا که متدهای #code-inline("HighScoreStorage") استثنای بررسی‌شونده#footnote[#en[Checked Exception]] اعلان نمی‌کنند، در خطای پایگاه داده #code-inline("SQLException") را در لایهٔ #code-inline("io") مدیریت و از طریق ناظر یا استثنای دامنه به رابط کاربری گزارش کنید.

  == ذخیره و بازیابی وضعیت جاری بازی

  بازیکن باید بتواند از طریق منوی توقف، یعنی وضعیت #code-inline("PAUSED")، یا کلید میان‌بر #code-inline("S")، وضعیت فعلی بازی را با استفاده از سریال‌سازی جاوا در تک‌فایل مشترک #code-inline("saves/savegame.ser") ذخیره کند (در صورت نبود پوشهٔ #code-inline("saves")، برنامه آن را می‌سازد و ذخیرهٔ تازه روی فایل قبلی می‌نویسد). در همان اجرا یا اجرای بعدی برنامه، او باید بتواند از منوی اصلی گزینهٔ بارگذاری بازی را انتخاب کند.

  اطلاعات ذخیره‌شده باید حداقل شامل موارد زیر باشد:

  - شناسهٔ بازیکن، یعنی #code-inline("players.id")
  - شمارهٔ مرحلهٔ فعلی
  - وضعیت پیش از توقف: #code-inline("READY") یا #code-inline("RUNNING")
  - فهرست آجرهای باقی‌مانده (نوع، مختصات پیکسلی، مختصات سطر و ستون در شبکه و مقاومت اولیه و فعلی هر آجر) همراه با ابعاد شبکهٔ مرحله، یعنی #code-inline("rows") و #code-inline("cols") (در صورت استفاده از آجرهای مقیاس‌دهی‌شده، عرض و ارتفاع آجر نیز ذخیره یا از #code-inline("rows") و #code-inline("cols") بازمحاسبه شود)
  - موقعیت و بردار سرعت تمام توپ‌های فعال، همراه با مقدار #code-inline("ballSpeed") مرحله (برای پرتاب پس از بارگذاری در وضعیت #code-inline("READY"))
  - موقعیت و عرض فعلی سکو
  - امتیاز کل تا این لحظه، امتیاز کسب‌شده در همین مرحله و تعداد آجرهای شکسته‌شده در همین مرحله
  - تعداد جان‌ها
  - پاورآپ‌های فعال (همراه زمان باقی‌مانده‌شان) و پاورآپ‌های در حال سقوط روی صفحه

  همچنین مقدار تجمعی زمان فعال مرحله، که در بخش آمار توضیح داده شده است، باید همراه وضعیت بازی ذخیره و بازیابی شود.

  #note[رفتار مورد انتظار پس از بارگذاری][
    پس از بارگذاری فایل ذخیره، بازی دقیقاً با همان چینش آجرهای باقی‌مانده، همان امتیاز و جان‌ها و وضعیت پاورآپ‌ها بازیابی می‌شود، بازیکن فعال جلسه به #code-inline("players.id") ذخیره‌شده تغییر می‌کند و نمایش پروفایل در منوی اصلی نیز با آن هم‌گام می‌شود. بازی پس از بارگذاری در وضعیت #code-inline("PAUSED") قرار می‌گیرد تا بازیکن غافلگیر نشود. با گزینهٔ ادامه، بازی به وضعیت ذخیره‌شدهٔ پیش از توقف برمی‌گردد. اگر بازیکن ذخیره‌شده در پایگاه داده وجود نداشته باشد (برخلاف خطای دسترسی به پایگاه داده در حین بازی)، پیام مناسب نمایش داده می‌شود و بازی در #code-inline("MAIN_MENU") می‌ماند. پیش از اعمال وضعیت بازیابی‌شده، معتبر بودن فیلدهای کلیدی مانند مثبت بودن #code-inline("ballSpeed")، #code-inline("rows")، #code-inline("cols") و تهی‌نبودن فهرست توپ‌ها را بررسی کنید.
  ]

  == محدودیت‌ها و شرایط خاص

  - *ممنوعیت ذخیرهٔ اجزای گرافیکی و فهرست ناظران:* هیچ‌یک از کلاس‌های کتابخانهٔ گرافیکی، مانند #code-inline("JPanel") و #code-inline("Timer") در #en[Swing] یا #code-inline("GraphicsProgram") در #en[ACM]، نباید سریالی شوند. همچنین فهرست #code-inline("GameObserver") در مدل به اجزای نما اشاره دارد؛ بنابراین پیشنهاد می‌شود یک شیء انتقال داده#footnote[#en[DTO: Data Transfer Object]] جداگانه مانند #code-inline("GameStateSnapshot") را سریالی کنید تا خطای #code-inline("NotSerializableException") رخ ندهد (اگر فیلد ناظران را #code-inline("transient") بگذارید، پس از بازیابی مقدار آن #code-inline("null") می‌شود و باید فهرست و ناظران آن را دوباره مقداردهی کنید). تعریف #code-inline("serialVersionUID") در کلاس‌های سریالی توصیه می‌شود.
  - *مدیریت خطای فایل ذخیره:* در صورت نبود فایل ذخیره، خراب بودن فایل، یافت‌نشدن کلاس #code-inline("ClassNotFoundException") یا ناسازگاری نسخهٔ کلاس‌ها مانند #code-inline("InvalidClassException") و سایر خطاهای #code-inline("IOException")، برنامه نباید متوقف شود؛ بلکه باید خطا را به شکل ایمن مدیریت کرده و پیام مناسب را نمایش دهد.
  - *مدیریت خطای پایگاه داده:* اگر باز کردن پایگاه داده یا اجرای یک پرس‌وجو با #code-inline("SQLException") شکست بخورد، برنامه نباید متوقف شود. پیام مناسب نمایش داده می‌شود و بازی بدون ثبت آمار ادامه پیدا می‌کند.
]
