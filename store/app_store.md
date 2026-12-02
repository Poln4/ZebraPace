# App Store Connect — texts to paste

Bundle ID: `com.paulina.zebrapace` · Version 1.0 · Contact: paulina404@gmail.com
Localizations: English (U.S.) as primary, Spanish (Mexico), Chinese (Traditional).

App names are unique across the whole App Store, so these differ from the Play names, which were taken here.

Limits: name 30 characters, subtitle 30, promotional text 170, description 4000,
keywords 100 (commas, no spaces after them). Apple searches the name and
subtitle too, so keywords don't repeat their words.

---

## General → App Information

- **Name / Subtitle:** per language, below.
- **Category:** Primary **Health & Fitness**. Secondary: **Lifestyle**, or leave it empty. Not Medical: that category gets reviewed as a medical app, and ZebraPace isn't one.
- **Content Rights:** "Yes, it contains, shows or accesses third-party content" → "I have the necessary rights". The third-party content is Open-Meteo's weather data (CC BY 4.0) and the bundled OFL fonts.
- **Age Rating:** see the questionnaire answers below.
- **Privacy Policy URL** (App Privacy page asks for it): `https://zebrapace.netlify.app/privacy.html`
- **User Privacy Choices URL:** leave empty (no ads, no tracking, nothing to opt out of).

### Age Rating questionnaire

Answer honestly; Apple works out the rating from the answers.

- Parental controls: No · Age assurance: No
- Unrestricted web access: No
- User-generated content: No. Display names and challenge names are seen only inside private invite-only groups; there's no public content.
- Messaging and chat: No
- Advertising: No
- Violence, sexual content, profanity, horror, alcohol/drugs, gambling, contests: None
- Health or wellness topics: **Yes**
- Medical or treatment information: **Infrequent** (pain-zone advice during exercise, and stand-test hints worded as "worth mentioning to your doctor")

### App Compliance

- **Regulated medical device:** No. ZebraPace is a self-tracking tool. It doesn't diagnose, treat or monitor a condition for clinical decisions.
- **Digital Services Act (EU) trader status:** **Not a trader** while the app is free with no in-app purchases. If the paid backup tier ships, switch to trader; Apple then shows your address, phone and email on the EU product page.
- **Export compliance / encryption:** the app uses only standard HTTPS. Answer "None of the algorithms mentioned above". To skip the question on every build, `ITSAppUsesNonExemptEncryption = NO` can be added to Info.plist.

---

## Pricing and Availability

- **Price:** Free (USD 0)
- **Availability:** all countries **except China mainland**. Apple requires an ICP filing number there. Traditional Chinese covers Taiwan, Hong Kong and Macau.
- **Pre-order:** No
- **Distribution:** Public. App Store for Apple Vision Pro and "Mac (Apple silicon)": turn both **off**. They have never been tested there.

---

## Version 1.1.0 → Prepare for Submission

Shared across languages:

- **Support URL:** `https://zebras.paulinavl.com/support/`
- **Marketing URL:** `https://zebras.paulinavl.com/pace/`
- **Copyright:** `2026 Paulina Valenzuela Lagos`
- **Build:** 13 (1.1.0). 1.0.0 is approved and closed, so first create version 1.1.0 (App Store tab → "+" next to iOS App). Upload `build/ios/ipa/ZebraPace.ipa` with Transporter, wait for it to finish processing, then pick it here.
- **Version release:** "Manually release this version", so it doesn't go live while you're asleep.
- **Screenshots:** 6.9" iPhone (1320 × 2868) is required. One set per language if you have them; otherwise the English set is used everywhere. The iPad is not needed unless the app is marked for iPad.

### App Review Information

- **Sign-in required:** No (unchecked)
- **Contact:** your name, phone, paulina404@gmail.com
- **Notes:**

```
No account is needed. On first launch the app asks you to set a local password of your choice (at least 4 characters); it only protects data on the device and can be anything, for example 1234.

Apple Health is optional: Settings → Apple Health → Connect. ZebraPace reads steps, workouts, active energy, heart rate, resting heart rate, HRV and sleep to pre-fill the log, and writes only the body weight the user types in (Vitals → Body metrics → Save). Everything works without Health too, by typing values in.

The optional Together tab (challenges with friends) signs in with any email address via a one-time code sent by email.

This version has no in-app purchases. The Zebras+ insight features are free for everyone in this version: longer ranges in Insights (6 months, 1 year, All), Insights → Patterns → "Your pattern over months", Insights → Overview → "Compare periods" and Insights → Records → "Physio report" (a two-page PDF). Settings → Zebras+ says they are free for now. They need some logged history to show results; with an empty log they say how much is needed.

ZebraPace is a self-tracking tool for people with Ehlers-Danlos syndrome, post-exertional malaise and dysautonomia. It is not a medical device and does not diagnose or treat any condition; the stand test and pain-zone texts only suggest talking to a doctor.
```

---

## Listing — English (U.S.)

**Name**

```
ZebraPace: Pace Your Energy
```

**Subtitle**

```
Gentle energy pacing for EDS
```

**Promotional text**

```
Pace your energy with EDS, PEM or dysautonomia. Gentle step goals, a training plan with pain monitoring, a stand test, and rest that always counts.
```

**Keywords**

```
ehlers-danlos,hEDS,HSD,POTS,dysautonomia,PEM,ME/CFS,chronic illness,fatigue,flare,spoon,tracker
```

**Description**

```
ZebraPace helps you pace your energy when you live with Ehlers-Danlos syndrome (EDS/HSD), post-exertional malaise (PEM) or dysautonomia. It's made by a zebra, for other zebras, around one idea: grow about 1% at a time, and treat rest as part of the plan, not a failure.

PACE YOUR DAY
• Step goals that grow gently from your own recent baseline, with a caution line before you overdo it
• Rest days and flare days never drag down your averages or break a streak
• A quick check that tells ordinary muscle soreness from a possible PEM crash, and eases today's step range when it's the second
• A low-energy view that shows only the essentials

FOLLOW YOUR OWN TRAINING PLAN
• Put your physio's routine into sessions, exercises and the small steps between them
• Full, low-day or minimum versions of each session, so a hard day still counts
• Pain monitoring during exercise and a next-morning check before you move up a step
• A fear ladder for slowly getting back to movements that feel scary

AUTONOMIC SIGNALS
• Resting heart rate and HRV shown next to your own usual
• An active stand test (1, 3 and 10 minutes) with notes worth taking to your doctor
• Blood pressure from your own cuff, and sweating

LOG WHAT MATTERS, AS OFTEN AS YOU LIKE
• Mood and body check-ins through the day
• Sleep (including REM, deep sleep and nightmares), water, protein, supplements and weight
• Activities, calisthenics progressions with a comfort score, therapies, braces and injuries

SEE YOUR PATTERNS
• Delayed symptoms: how your body feels a few days after busier days
• Effort (heart rate) against symptoms, and air pressure against pain
• Monthly summaries and stripes that count every kind of day you showed up for yourself, rest included
• A PDF summary to take to your doctor or physical therapist

APPLE HEALTH (OPTIONAL)
Connect Apple Health to fill in steps, sleep, workouts, heart rate, resting heart rate and HRV automatically. The only thing ZebraPace writes back is the weight you type in. Everything can also be entered by hand.

CHALLENGES WITH FRIENDS (OPTIONAL)
Steps, sleep, activity, logging or weight challenges where each person scores against their own daily goal, so different bodies can take part fairly.

PRIVATE BY DESIGN
• Your health log stays on your iPhone
• No ads, no analytics, no tracking
• App lock with a password or Face ID
• Export or delete all your data at any time
• An account is optional and only used for challenges

Available in English, Spanish and Traditional Chinese.

ZebraPace is a self-tracking tool, not a medical device. It does not diagnose or treat any condition and does not replace your doctor, physical therapist or other care providers.
```

---

## Listing — Spanish (Mexico)

**Nombre**

```
ZebraPace: dosifica tu energía
```

**Subtítulo**

```
Dosifica tu energía con EDS
```

**Texto promocional**

```
Dosifica tu energía con EDS, PEM o disautonomía. Metas de pasos suaves, un plan de entrenamiento con control del dolor, prueba de pie y descanso que siempre cuenta.
```

**Palabras clave**

```
ehlers-danlos,hEDS,HSD,POTS,disautonomía,PEM,EM/SFC,enfermedad crónica,fatiga,crisis,cucharas
```

**Descripción**

```
ZebraPace te ayuda a dosificar tu energía si vives con síndrome de Ehlers-Danlos (EDS/HSD), malestar post-esfuerzo (PEM) o disautonomía. La creó una cebra para otras cebras, en torno a una idea: crecer más o menos un 1 % a la vez, y tratar el descanso como parte del plan, no como un fracaso.

DOSIFICA TU DÍA
• Metas de pasos que crecen con suavidad desde tu propia base reciente, con una línea de precaución antes de que te excedas
• Los días de descanso y de crisis nunca bajan tus promedios ni rompen una racha
• Una revisión rápida que distingue el dolor muscular común de una posible crisis de PEM, y suaviza el rango de pasos del día cuando es lo segundo
• Una vista para días de poca energía que muestra solo lo esencial

SIGUE TU PROPIO PLAN DE ENTRENAMIENTO
• Arma la rutina de tu kinesiólogo en sesiones, ejercicios y los pequeños pasos entre ellos
• Versión completa, de día bajo o mínima de cada sesión, para que un día difícil también cuente
• Control del dolor durante el ejercicio y una revisión a la mañana siguiente antes de subir de paso
• Una escalera del miedo para volver de a poco a movimientos que asustan

SEÑALES AUTONÓMICAS
• Frecuencia cardíaca en reposo y VFC junto a tus valores habituales
• Una prueba de pie activa (1, 3 y 10 minutos) con notas que vale la pena llevar a tu médico
• Presión arterial de tu propio manguito, y sudoración

REGISTRA LO QUE IMPORTA, LAS VECES QUE QUIERAS
• Check-ins de ánimo y cuerpo durante el día
• Sueño (incluidos REM, sueño profundo y pesadillas), agua, proteína, suplementos y peso
• Actividades, progresiones de calistenia con nivel de comodidad, terapias, ortesis y lesiones

DESCUBRE TUS PATRONES
• Síntomas tardíos: cómo se siente tu cuerpo unos días después de los días más activos
• Esfuerzo (frecuencia cardíaca) frente a síntomas, y presión atmosférica frente a dolor
• Resúmenes mensuales y rayas que cuentan cada tipo de día en que te cuidaste, descanso incluido
• Un resumen en PDF para llevar a tu médico o kinesiólogo

APPLE SALUD (OPCIONAL)
Conecta Apple Salud para completar automáticamente pasos, sueño, entrenamientos, frecuencia cardíaca, frecuencia cardíaca en reposo y VFC. Lo único que ZebraPace escribe de vuelta es el peso que ingresas. Todo se puede ingresar también a mano.

RETOS CON AMIGOS (OPCIONAL)
Retos de pasos, sueño, actividad, registro o peso en los que cada persona suma puntos según su propia meta diaria, para que cuerpos distintos participen en igualdad.

PRIVADA POR DISEÑO
• Tu registro de salud se queda en tu iPhone
• Sin anuncios, sin analítica, sin rastreo
• Bloqueo con contraseña o Face ID
• Exporta o borra todos tus datos cuando quieras
• La cuenta es opcional y solo sirve para los retos

Disponible en español, inglés y chino tradicional.

ZebraPace es una herramienta de autorregistro, no un dispositivo médico. No diagnostica ni trata ninguna condición y no reemplaza a tu médico, kinesiólogo ni a otros profesionales que te acompañan.
```

---

## Listing — Chinese (Traditional)

**名稱**

```
斑馬Pace：調配你的體力
```

**副標題**

```
為 EDS 打造的溫和體力配速
```

**推廣文字**

```
為 EDS、PEM 與自律神經失調患者調配體力。溫和的步數目標、附疼痛監測的訓練計畫、站立測試，休息永遠算數。
```

**關鍵字**

```
埃勒斯-當洛斯,EDS,HSD,POTS,自律神經失調,PEM,慢性疲勞,慢性病,疲勞,發作,症狀追蹤,湯匙理論
```

**描述**

```
ZebraPace 幫助患有埃勒斯-當洛斯症候群（EDS/HSD）、運動後不適（PEM）或自律神經失調的你調配體力。它由一隻斑馬為其他斑馬打造，核心理念只有一個：每次成長大約 1%，並把休息當作計畫的一部分，而不是失敗。

調配你的一天
• 步數目標從你自己近期的基準線溫和成長，並在你過度勞累之前提供警戒線
• 休息日與發作日絕不會拉低你的平均值或中斷紀錄
• 快速檢查，分辨一般肌肉痠痛與可能的 PEM 崩潰；若是後者，會放緩當天的步數範圍
• 低能量日檢視只顯示最必要的項目

跟著你自己的訓練計畫
• 把物理治療師給你的運動整理成課程、動作，以及中間的小步驟
• 每個課程都有完整、低能量日與最低限度版本，辛苦的日子也算數
• 運動時的疼痛監測，以及進到下一步之前的隔天早晨檢查
• 恐懼階梯，幫你慢慢重新面對令人害怕的動作

自律神經訊號
• 靜止心率與心率變異度（HRV）和你平常的數值並列顯示
• 主動站立測試（1、3 與 10 分鐘），附上值得和醫師討論的提示
• 你自己壓脈帶量的血壓，以及出汗紀錄

記錄重要的事，想記幾次都可以
• 一天中隨時記錄心情與身體狀態
• 睡眠（包括快速動眼期、深層睡眠與惡夢）、飲水、蛋白質、補充品與體重
• 活動、附舒適度評分的徒手訓練進階、治療、護具與受傷

看見你的模式
• 延遲症狀：較活躍的日子過後幾天，身體的感受如何
• 運動強度（心率）與症狀的關係，以及氣壓與疼痛的關係
• 每月摘要，以及記錄你每一個照顧自己的日子（包括休息日）的條紋
• 可帶給醫師或物理治療師的 PDF 摘要

Apple 健康（選用）
連接 Apple 健康，即可自動填入步數、睡眠、體能訓練、心率、靜止心率與 HRV。ZebraPace 唯一寫回的資料是你輸入的體重。所有資料也都可以手動輸入。

和朋友一起挑戰（選用）
步數、睡眠、活動、記錄或體重挑戰，每個人都是和自己的每日目標比較，讓不同的身體都能公平參與。

從設計開始就注重隱私
• 你的健康紀錄留在你的 iPhone 上
• 沒有廣告、沒有分析工具、沒有追蹤
• 可用密碼或 Face ID 鎖定 App
• 隨時匯出或刪除你的所有資料
• 帳號是選用的，只用於挑戰

提供英文、西班牙文與繁體中文版本。

ZebraPace 是自我追蹤工具，不是醫療器材。它不會診斷或治療任何疾病，也無法取代你的醫師、物理治療師或其他照護人員。
```

---

## Trust & Safety → App Privacy

Matches `ios/Runner/PrivacyInfo.xcprivacy`. Apple counts data as collected only when it leaves the phone and is kept longer than needed to answer the request. The health log itself stays on the iPhone, so it isn't collected.

- **Do you or your third-party partners collect data from this app?** Yes
- **Tracking:** No, for every type

| Data type | Linked to the user | Used for tracking | Purpose | Why |
|---|---|---|---|---|
| Contact Info → Email Address | Yes | No | App Functionality | Optional account for challenges (one-time code sign-in) |
| Contact Info → Name | Yes | No | App Functionality | Display name shown to the challenge group |
| Health & Fitness → Health | Yes | No | App Functionality | Weight in weight challenges, and rest/flare days |
| Health & Fitness → Fitness | Yes | No | App Functionality | Daily challenge values: steps, sleep hours, active minutes |
| Diagnostics → Crash Data | No | No | App Functionality | Anonymous error reports (no user ID, email or health data), deleted after about 90 days |

Not collected:
- **Location:** the place typed for weather is sent to Open-Meteo only to answer that request and isn't kept, so under Apple's definition it isn't collected. (Play's Data safety form is stricter, which is why Play lists it.)
- **Apple Health data:** stays on the iPhone, except the challenge totals above.

If Apple asks about Health data use in review: HealthKit data is never used for advertising or sold, and never stored in iCloud.

---

## Trust & Safety → App Accessibility

Accessibility labels say what the app supports in its main tasks, so only tick what you've tried on the iPhone yourself:

- **Larger Text:** the app follows the iPhone's text size and has its own size setting on top. Tick it only after checking Vitals and Plan at the largest size with nothing cut off.
- **VoiceOver, Voice Control, Sufficient Contrast, Differentiate Without Color, Reduced Motion:** not tested. Leave them unticked for now.
- **Dark Interface:** No. The app has no dark mode.
- **Captions, Audio Descriptions:** don't apply (no video or audio).

Leaving the section empty is allowed for now; Apple shows "not provided".

---

## Sections to leave alone for 1.0

In-App Events, Custom Product Pages, Product Page Optimization, Promo Codes, Game Center, Nominations: nothing to set up.

In-App Purchases and Subscriptions: not in this submission. Build 12 sells nothing (Zebras+ is free for now: `PlusConstants.preview`). When the build that turns purchases on is ready, attach the Zebras+ subscriptions to that version, add the subscription terms (length, price, Terms of Use link) to the description, and say in the listing which features need Zebras+.

---

## TestFlight — 1.1.0 (13) → Test Information → What to Test

One per localization (English U.S., Spanish Mexico, Chinese Traditional).

**English (U.S.)**
```
New in this build:
• Zebras+ features, free for now (Settings → Zebras+ lists them). All are in Insights:
  – Longer ranges: 6 months, 1 year and All
  – Patterns → Your pattern over months: which delay your dips usually follow, and whether they're shrinking month by month (needs about two months of logs)
  – Overview → Compare periods: your last 1, 3 or 6 months against the months before or the same time last year
  – Records → Physio report: a two-page PDF with a 30-second summary, symptoms after sessions and your questions for the physio
• PDF summary: you now choose the period when exporting, any length, still free. Chinese prints correctly in both PDFs.
• Challenges: you can leave a challenge, and whoever created it can remove members.
• Fixed: the sign-in code is 8 digits.

Please check: the longer ranges and the comparison show sensible numbers for your own history; the physio report opens, fits on two pages and prints; your pattern over months matches how your crashes actually feel. Tell me anything that's confusing, wrong or worded badly.
```

**Spanish (Mexico)**
```
Novedades de esta versión:
• Funciones de Zebras+, gratis por ahora (Ajustes → Zebras+ las lista). Todas están en Estadísticas:
  – Rangos más largos: 6 meses, 1 año y Todo
  – Patrones → Tu patrón a lo largo de los meses: con qué desfase suelen llegar tus bajones y si se achican mes a mes (necesita unos dos meses de registros)
  – Resumen → Comparar períodos: tus últimos 1, 3 o 6 meses frente a los anteriores o a la misma época del año pasado
  – Registros → Informe para kinesiología: un PDF de dos páginas con un resumen de 30 segundos, síntomas después de las sesiones y tus preguntas para la kinesióloga o el kinesiólogo
• Resumen en PDF: ahora eliges el período al exportar, de cualquier largo, y sigue gratis.
• Desafíos: puedes salir de un desafío y quien lo creó puede quitar miembros.
• Corregido: el código para iniciar sesión tiene 8 dígitos.

Por favor revisa: que los rangos largos y la comparación muestren números razonables para tu propio historial; que el informe para kinesiología se abra, quepa en dos páginas y se pueda imprimir; que tu patrón a lo largo de los meses coincida con cómo vives tus crisis. Cuéntame cualquier cosa confusa, incorrecta o mal redactada.
```

**Chinese (Traditional)**
```
本版本新增：
• Zebras+ 功能，目前免費（設定 → Zebras+ 有列出）。全部都在「洞察」中：
  – 更長的範圍：6 個月、1 年和全部
  – 模式 → 你這幾個月的模式：你的低谷通常在幾天後出現，以及是否逐月變小（需要大約兩個月的紀錄）
  – 概覽 → 比較期間：最近 1、3 或 6 個月，和之前或去年同一時期比較
  – 紀錄 → 物理治療報告：兩頁的 PDF，包含 30 秒重點、活動後的症狀，以及你想問物理治療師的問題
• PDF 摘要：現在匯出時可以選擇任何長度的期間，仍然免費。兩份 PDF 的中文都能正確顯示。
• 挑戰：可以退出挑戰，建立者可以移除成員。
• 修正：登入驗證碼為 8 位數。

請幫忙確認：更長的範圍和比較期間是否顯示合理的數字；物理治療報告能否開啟、是否在兩頁內、能否列印；「你這幾個月的模式」是否符合你實際的崩潰經驗。有任何令人困惑、錯誤或用詞不好的地方都請告訴我。
```

**App Privacy:** no changes for 1.1.0 (13). The Zebras+ features run on the phone and send nothing; no purchases are possible, so nothing about purchases is collected.

---

## TestFlight — 1.0.0 (10) → Test Information → What to Test

One per localization (English U.S., Spanish Mexico, Chinese Traditional).

**English (U.S.)**
```
New in this build:
• Reminders (Settings → Reminders & alerts): quick check-in at times you choose, the soreness check on the two days after you log movement, and the weekly check-in on Sundays while a plan is active. All off by default and skipped on Rest or Flare days. Turning one on asks for notification permission.
• Pacing alerts: a notification when today's steps reach your goal, and one if they pass your caution line. Apple Health is checked in the background, so an alert can arrive late, especially while the phone is locked.
• Share with ZebraUp (Settings → ZebraUp): if you also use ZebraUp, it can read your last 30 days of steps, Rest/Flare days, heart readings and logged activity on this phone. Off by default; nothing goes online.
• Imported workouts: add extra weight, mental state and body feeling before tapping Add.
• Fixed: the Add button on detected workouts showed no text.
• Sources: health information now links to its sources (look for "Sources" on each card). The full list is in Settings → About → Sources & references.

Please check: reminders arrive at the times you set and not on Rest/Flare days; tapping one opens the right tab; pacing alerts arrive at most once each a day.
```

**Spanish (Mexico)**
```
Novedades de esta versión:
• Recordatorios (Ajustes → Recordatorios y alertas): registro rápido a las horas que elijas, revisión de dolor muscular los dos días después de registrar movimiento y revisión semanal los domingos mientras haya un plan activo. Todos desactivados por defecto y se omiten en días de Descanso o de Brote. Al activar uno se piden permisos de notificaciones.
• Alertas de ritmo: un aviso cuando tus pasos de hoy llegan a tu meta y otro si pasan tu línea de precaución. Apple Salud se revisa en segundo plano, así que una alerta puede llegar con retraso, sobre todo con el teléfono bloqueado.
• Compartir con ZebraUp (Ajustes → ZebraUp): si también usas ZebraUp, puede leer en este teléfono tus últimos 30 días de pasos, días de Descanso/Brote, frecuencia cardíaca y actividad registrada. Desactivado por defecto; nada sale a internet.
• Entrenamientos importados: agrega peso extra, estado mental y sensación corporal antes de tocar Agregar.
• Corregido: el botón Agregar de los entrenamientos detectados no mostraba texto.
• Fuentes: la información de salud ahora enlaza a sus fuentes (busca "Fuentes" en cada tarjeta). La lista completa está en Ajustes → Acerca de → Fuentes y referencias.

Por favor revisa: que los recordatorios lleguen a las horas elegidas y no en días de Descanso/Brote; que al tocarlos se abra la pestaña correcta; que las alertas de ritmo lleguen como máximo una vez cada una al día.
```

**Chinese (Traditional)**
```
本版本新增：
• 提醒（設定 → 提醒與警示）：在你選擇的時間提醒快速紀錄；紀錄活動後的兩天提醒痠痛檢查；計畫進行中時於每週日提醒每週回顧。全部預設關閉，休息日或發作日會略過。開啟時會詢問通知權限。
• 步調警示：今天的步數達到目標時通知一次，超過警戒線時再通知一次。會在背景檢查 Apple 健康，因此警示可能延遲，尤其是手機鎖定時。
• 與 ZebraUp 分享（設定 → ZebraUp）：如果你也使用 ZebraUp，它可以在這支手機上讀取你最近 30 天的步數、休息／發作日、心率和已紀錄的活動。預設關閉，不會上傳到網路。
• 匯入的體能訓練：按「新增」前可以加入額外負重、心理狀態和身體感受。
• 修正：偵測到的體能訓練上「新增」按鈕沒有顯示文字。
• 資料來源：健康資訊現在都附有資料來源連結（每張卡片上的「資料來源」）。完整清單在 設定 → 關於 → 資料來源與參考文獻。

請幫忙確認：提醒是否在設定的時間出現、休息日或發作日不會出現；點提醒是否開啟正確的分頁；步調警示每種每天最多一次。
```

---

## App Review — reply to the 1.4.1 rejection of 1.0 (8)

Submit 1.0.0 (10), then answer in App Store Connect → the rejected submission → Reply to App Review:

```
Thank you for the review. Version 1.0.0 (10) adds citations for all medical and health information in ZebraPace:

1. A complete list of 29 sources (peer-reviewed papers, consensus statements and the NICE guideline), each linking to the original publication: Settings (gear icon, top right) → About ZebraPace → Sources & references. It is also linked from the first welcome/disclaimer screen.
2. A "Sources" link directly on every screen that gives health information: Movement tab: Steps (pacing envelope), "Autonomic signals", the Stand test (POTS / orthostatic hypotension criteria) and "When to stop". Vitals tab: "Soreness or Crash?" and Sleep. Plan tab: "Ready for the next step?" and the fear-of-movement ladder. Insights tab: "Energy & METs". Tapping it shows the sources for that topic and opens each one.
3. Every item in Insights → "Why this app works this way" now shows its sources as tappable links.

The Sources page also states that ZebraPace's step goal and caution line are app defaults rather than clinical thresholds, and that the app is not a medical device and does not diagnose.
```

