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

## Version 1.1.2 → Prepare for Submission

Shared across languages:

- **Support URL:** `https://zebras.paulinavl.com/support/`
- **Marketing URL:** `https://zebras.paulinavl.com/pace/`
- **Copyright:** `2026 Paulina Valenzuela Lagos`
- **Build:** 17 (1.1.2). 1.1.0 and 1.1.1 are closed, so first create version 1.1.2 (App Store tab → "+" next to iOS App, or rename the open 1.1.0 draft to 1.1.2). Upload the new `build/ios/ipa/ZebraPace.ipa` with Transporter, wait for it to finish processing, then pick it here. Don't upload `build/ios/ipa-1.1.1/`: that's the older build 14. If builds 15 or 16 are already uploaded, pick 17 instead.
- **What's New in This Version:** per language, under "What's New — 1.1.2" below. It covers everything since 1.0.0, because 1.1.0 and 1.1.1 never reached the App Store.
- **Version release:** "Manually release this version", so it doesn't go live while you're asleep.
- **Screenshots:** 6.9" iPhone (1320 × 2868) is required. One set per language if you have them; otherwise the English set is used everywhere. The iPad is not needed unless the app is marked for iPad.

### App Review Information

- **Sign-in required:** No (unchecked)
- **Contact:** your name, phone, paulina404@gmail.com
- **Notes:**

```
No account is needed. On first launch the app asks you to set a local password of your choice (at least 4 characters); it only protects data on the device and can be anything, for example 1234.

Apple Health is optional: Settings → Apple Health → Connect. ZebraPace reads steps, workouts, active energy, heart rate, resting heart rate, HRV, sleep and water to pre-fill the log. It writes only two things: the body weight the user types in (Vitals → Body metrics → Save) and the day's water total from the hydration log (Vitals → Hydration). Water that other apps logged is shown under the hydration bar but not added, so nothing counts twice. Everything works without Health too, by typing values in.

Widgets: touch and hold the Home Screen or Lock Screen → Edit → Add Widget → ZebraPace. They show today's steps against the user's own goal and caution line.

Check-in reminder buttons: Settings → Reminders & alerts → turn on the quick check-in reminder. When it arrives, touch and hold it to log how the body feels (Achy / Manageable / Good) without opening the app.

The optional Together tab (challenges with friends) signs in with any email address via a one-time code sent by email.

AI weekly summary (Insights → Overview → "Your week in words"): runs entirely on the iPhone with Apple's on-device model (Foundation Models framework, iOS 26+, Apple Intelligence devices). Nothing is sent to any server and no account is needed. "What does the AI read?" shows the exact lines the model reads. On devices without Apple Intelligence the card is hidden; with Apple Intelligence turned off it says how to turn it on. The summary is display only and never changes goals or warnings.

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
• Home Screen and Lock Screen widgets with today's steps against your goal and caution line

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
• Log how your body feels straight from the check-in reminder
• Sleep (including REM, deep sleep and nightmares), water, protein, supplements and weight
• Activities, calisthenics progressions with a comfort score, therapies, braces and injuries

SEE YOUR PATTERNS
• Delayed symptoms: how your body feels a few days after busier days
• Effort (heart rate) against symptoms, and air pressure against pain
• Monthly summaries and stripes that count every kind of day you showed up for yourself, rest included
• A PDF summary to take to your doctor or physical therapist
• On iPhones with Apple Intelligence: a short summary of your week in plain words, written on your iPhone

APPLE HEALTH (OPTIONAL)
Connect Apple Health to fill in steps, sleep, workouts, heart rate, resting heart rate and HRV automatically. ZebraPace writes back only the weight you type in and your daily water total. Everything can also be entered by hand.

CHALLENGES WITH FRIENDS (OPTIONAL)
Steps, sleep, activity, logging or weight challenges where each person scores against their own daily goal, so different bodies can take part fairly.

PRIVATE BY DESIGN
• Your health log stays on your iPhone
• No ads, no analytics, no tracking
• App lock with a password or Face ID
• Export or delete all your data at any time
• An account is optional and only used for challenges

Light, dark and high contrast looks. Available in English, Spanish and Traditional Chinese.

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
• Widgets para la pantalla de inicio y la pantalla bloqueada con tus pasos de hoy frente a tu meta y tu línea de precaución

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
• Anota cómo se siente tu cuerpo directo desde el recordatorio de registro
• Sueño (incluidos REM, sueño profundo y pesadillas), agua, proteína, suplementos y peso
• Actividades, progresiones de calistenia con nivel de comodidad, terapias, ortesis y lesiones

DESCUBRE TUS PATRONES
• Síntomas tardíos: cómo se siente tu cuerpo unos días después de los días más activos
• Esfuerzo (frecuencia cardíaca) frente a síntomas, y presión atmosférica frente a dolor
• Resúmenes mensuales y rayas que cuentan cada tipo de día en que te cuidaste, descanso incluido
• Un resumen en PDF para llevar a tu médico o kinesiólogo
• En iPhones con Apple Intelligence: un resumen breve de tu semana en palabras simples, escrito en tu iPhone

APPLE SALUD (OPCIONAL)
Conecta Apple Salud para completar automáticamente pasos, sueño, entrenamientos, frecuencia cardíaca, frecuencia cardíaca en reposo y VFC. ZebraPace solo escribe de vuelta el peso que ingresas y tu total diario de agua. Todo se puede ingresar también a mano.

RETOS CON AMIGOS (OPCIONAL)
Retos de pasos, sueño, actividad, registro o peso en los que cada persona suma puntos según su propia meta diaria, para que cuerpos distintos participen en igualdad.

PRIVADA POR DISEÑO
• Tu registro de salud se queda en tu iPhone
• Sin anuncios, sin analítica, sin rastreo
• Bloqueo con contraseña o Face ID
• Exporta o borra todos tus datos cuando quieras
• La cuenta es opcional y solo sirve para los retos

Apariencia clara, oscura y de alto contraste. Disponible en español, inglés y chino tradicional.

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
• 主畫面與鎖定畫面小工具，顯示今天的步數與你的目標和警戒線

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
• 直接從紀錄提醒記下身體感受
• 睡眠（包括快速動眼期、深層睡眠與惡夢）、飲水、蛋白質、補充品與體重
• 活動、附舒適度評分的徒手訓練進階、治療、護具與受傷

看見你的模式
• 延遲症狀：較活躍的日子過後幾天，身體的感受如何
• 運動強度（心率）與症狀的關係，以及氣壓與疼痛的關係
• 每月摘要，以及記錄你每一個照顧自己的日子（包括休息日）的條紋
• 可帶給醫師或物理治療師的 PDF 摘要
• 在支援 Apple Intelligence 的 iPhone 上：用簡單的文字回顧你的一週，直接在 iPhone 上撰寫

Apple 健康（選用）
連接 Apple 健康，即可自動填入步數、睡眠、體能訓練、心率、靜止心率與 HRV。ZebraPace 只會寫回你輸入的體重與每日飲水總量。所有資料也都可以手動輸入。

和朋友一起挑戰（選用）
步數、睡眠、活動、記錄或體重挑戰，每個人都是和自己的每日目標比較，讓不同的身體都能公平參與。

從設計開始就注重隱私
• 你的健康紀錄留在你的 iPhone 上
• 沒有廣告、沒有分析工具、沒有追蹤
• 可用密碼或 Face ID 鎖定 App
• 隨時匯出或刪除你的所有資料
• 帳號是選用的，只用於挑戰

提供淺色、深色與高對比外觀。提供英文、西班牙文與繁體中文版本。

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

**AI weekly summary (from 1.1.2):** nothing to declare. It runs on the iPhone with Apple's on-device model, so no data leaves the phone.

If Apple asks about Health data use in review: HealthKit data is never used for advertising or sold, and never stored in iCloud. It leaves the phone only for challenge daily totals the user chooses to share. The AI weekly summary runs on the device.

---

## Trust & Safety → App Accessibility

Accessibility labels say what the app supports in its main tasks, so only tick what you've tried on the iPhone yourself:

- **Larger Text:** the app follows the iPhone's text size and has its own size setting on top. Tick it only after checking Vitals and Plan at the largest size with nothing cut off.
- **Dark Interface:** from 1.1.2, **Yes**: Settings → Appearance → Dark or Match phone. Tick it once you've looked through the main screens in dark on your own iPhone.
- **Sufficient Contrast:** from 1.1.2 there's a high contrast mode (Settings → Appearance), which also turns on by itself with the iPhone's Increase Contrast. All text meets 7:1 in it, checked in the tests. Tick it after a look on your iPhone.
- **VoiceOver, Voice Control, Differentiate Without Color, Reduced Motion:** not tested. Leave them unticked for now.
- **Captions, Audio Descriptions:** don't apply (no video or audio).

Leaving the section empty is allowed for now; Apple shows "not provided".

---

## Sections to leave alone for 1.0

In-App Events, Custom Product Pages, Product Page Optimization, Promo Codes, Game Center, Nominations: nothing to set up.

In-App Purchases and Subscriptions: not in this submission. Build 12 sells nothing (Zebras+ is free for now: `PlusConstants.preview`). When the build that turns purchases on is ready, attach the Zebras+ subscriptions to that version, add the subscription terms (length, price, Terms of Use link) to the description, and say in the listing which features need Zebras+.

---

## What's New — 1.1.2

App Store version page → "What's New in This Version", one per localization. Covers everything since 1.0.0.

**English (U.S.)**
```
New in this version:
• Widgets: today's steps against your goal and caution line, on your Home Screen or Lock Screen.
• Log how your body feels straight from the check-in reminder, without opening the app.
• Dark mode and a high contrast mode: Settings → Appearance.
• Water is saved to Apple Health, and water other apps logged shows under your hydration bar.
• Your week in words: on iPhones with Apple Intelligence, a short summary of your last 7 days (Insights → Overview), written on your iPhone. Nothing is sent anywhere.
• Strength workouts from your Apple Watch can also be logged as calisthenics, with the heart rate filled in.
• Insights shows how hard your workouts were in plain words: light, moderate or vigorous, compared with the period before.
• Zebras+ insights, free for now: longer ranges (6 months, 1 year, All), your pattern over months, comparing periods, and a two-page physio report.
• PDF summary: choose any period when exporting. Chinese now prints correctly.
• Challenges: leave a challenge, and the creator can remove members.
• Fixed: sign-in codes have 8 digits.
```

**Spanish (Mexico)**
```
Novedades:
• Widgets: tus pasos de hoy frente a tu meta y tu línea de precaución, en la pantalla de inicio o la pantalla bloqueada.
• Anota cómo se siente tu cuerpo directo desde el recordatorio de registro, sin abrir la app.
• Modo oscuro y modo de alto contraste: Ajustes → Apariencia.
• El agua se guarda en Apple Salud, y el agua que registraron otras apps aparece bajo tu barra de hidratación.
• Tu semana en palabras: en iPhones con Apple Intelligence, un resumen breve de tus últimos 7 días (Estadísticas → Resumen), escrito en tu iPhone. No se envía nada.
• Los entrenamientos de fuerza del Apple Watch también se pueden registrar como calistenia, con el pulso ya anotado.
• Estadísticas muestra qué tan intensos fueron tus entrenamientos en palabras simples: ligero, moderado o intenso, comparado con el período anterior.
• Funciones de Zebras+, gratis por ahora: rangos más largos (6 meses, 1 año, Todo), tu patrón a lo largo de los meses, comparar períodos e informe para kinesiología de dos páginas.
• Resumen en PDF: eliges cualquier período al exportar. El chino ahora se imprime bien.
• Desafíos: puedes salir de uno y quien lo creó puede quitar miembros.
• Corregido: los códigos de inicio de sesión tienen 8 dígitos.
```

**Chinese (Traditional)**
```
本版本新增：
• 小工具：在主畫面或鎖定畫面查看今天的步數與你的目標和警戒線。
• 直接從紀錄提醒記下身體感受，不必開啟 App。
• 深色模式與高對比模式：設定 → 外觀。
• 飲水量會存入 Apple 健康，其他 App 紀錄的飲水量會顯示在你的飲水進度條下方。
• 用文字回顧你的一週：在支援 Apple Intelligence 的 iPhone 上，為你最近 7 天寫的簡短摘要（洞察 → 概覽），直接在 iPhone 上撰寫，不會傳送任何資料。
• Apple Watch 的肌力訓練也可以記錄為徒手訓練，心率會自動填入。
• 洞察用簡單的文字說明你的運動有多費力：輕度、中等或高強度，並與前一段期間比較。
• Zebras+ 功能，目前免費：更長的範圍（6 個月、1 年、全部）、你這幾個月的模式、比較期間，以及兩頁的物理治療報告。
• PDF 摘要：匯出時可選擇任何期間；中文現在可以正確顯示。
• 挑戰：可以退出挑戰，建立者可以移除成員。
• 修正：登入驗證碼為 8 位數。
```

---

## TestFlight — 1.1.2 (17) → Test Information → What to Test

Only what's new since build 15 (build 16 has the same features; 17 only adds an Android fix). If build 15 never reached testers, paste the build 15 text below and add these lines to it.

**English (U.S.)**
```
New in this build:
• Strength workouts as calisthenics: when an Apple Watch strength workout shows up in Movement, turn on "Also log as calisthenics" and tap Add. The workout is added as usual, then the calisthenics form opens with the workout's heart rate filled in. Log each exercise, then tap Done. The switch remembers your choice.
• Workout effort (Insights → Overview): the old "Energy & METs" card now says how hard your workouts were: mostly light, moderate or vigorous, minutes at each level with everyday examples, and whether it was more or less than the period before.

Please check: the calisthenics form opens with the right heart rate and saves each exercise; the effort card's words match how the workouts felt to you.
```

**Spanish (Mexico)**
```
Novedades de esta versión:
• Entrenamientos de fuerza como calistenia: cuando aparezca un entrenamiento de fuerza del Apple Watch en Movimiento, activa «Registrar también como calistenia» y toca Agregar. El entrenamiento se agrega como siempre y luego se abre el formulario de calistenia con el pulso del entrenamiento ya anotado. Registra cada ejercicio y toca Listo. El interruptor recuerda tu elección.
• Esfuerzo de los entrenamientos (Estadísticas → Resumen): la antigua tarjeta «Energía y METs» ahora dice qué tan intensos fueron tus entrenamientos: mayormente ligero, moderado o intenso, los minutos en cada nivel con ejemplos cotidianos, y si fue más o menos que el período anterior.

Por favor revisa: que el formulario de calistenia se abra con el pulso correcto y guarde cada ejercicio; que las palabras de la tarjeta de esfuerzo coincidan con cómo sentiste los entrenamientos.
```

**Chinese (Traditional)**
```
本版本新增：
• 肌力訓練記錄為徒手訓練：當 Apple Watch 的肌力訓練出現在「活動」中時，開啟「同時記錄為徒手訓練」並點「加入」。運動會照常加入，接著開啟徒手訓練表單，並自動填入這次運動的心率。記錄每個動作後點「完成」。開關會記住你的選擇。
• 運動費力程度（洞察 → 概覽）：原本的「能量消耗與 METs」卡片現在會說明你的運動有多費力：大多是輕度、中等或高強度、各強度的分鐘數與日常例子，以及和前一段期間相比是多還是少。

請幫忙確認：徒手訓練表單是否帶入正確的心率並儲存每個動作；費力程度卡片的描述是否符合你對這些運動的感受。
```

---

## TestFlight — 1.1.2 (15) → Test Information → What to Test

One per localization. Only what's new since build 14.

**English (U.S.)**
```
New in this build:
• Widgets: touch and hold the Home Screen or Lock Screen → Edit → Add Widget → ZebraPace. They show today's steps against your goal and caution line.
• Quick log from the reminder: with the quick check-in reminder on (Settings → Reminders & alerts), touch and hold the reminder and tap Achy, Manageable or Good. That logs how your body feels without opening the app; mental state is left empty.
• Appearance (Settings): Light, Dark or Match phone, plus High contrast.
• Water: with Apple Health connected, your day's water total is saved to Health (Browse → Nutrition → Water). Water other apps logged today shows under your hydration bar and isn't added to yours.
• Your week in words (Insights → Overview): on iPhones with Apple Intelligence (iPhone 15 Pro or newer, iOS 26+), a short summary of your last 7 days written by the iPhone itself. Free, no account, nothing leaves your phone. "What does the AI read?" shows the exact lines it reads. On other iPhones the card doesn't appear.

Please check: the widget updates after you open the app and through the day; the reminder buttons log the right feeling (check Vitals & Fuel afterwards); nothing is hard to read in Dark or High contrast; the water total in Health matches the app after you add, edit or delete a drink; the weekly summary sounds right for your week, names a possible crash plainly if you had one, and tells you nothing that isn't in your log. Please copy any summary that sounds wrong or odd and send it to me.
```

**Spanish (Mexico)**
```
Novedades de esta versión:
• Widgets: mantén presionada la pantalla de inicio o la pantalla bloqueada → Editar → Agregar widget → ZebraPace. Muestran tus pasos de hoy frente a tu meta y tu línea de precaución.
• Registro rápido desde el recordatorio: con el recordatorio de registro rápido activado (Ajustes → Recordatorios y alertas), mantén presionado el recordatorio y toca Adolorida, Manejable o Bien. Así anotas cómo se siente tu cuerpo sin abrir la app; el estado mental queda vacío.
• Apariencia (Ajustes): Clara, Oscura o Como el teléfono, además de Alto contraste.
• Agua: con Apple Salud conectado, el total de agua del día se guarda en Salud (Explorar → Nutrición → Agua). El agua que otras apps registraron hoy aparece bajo tu barra de hidratación y no se suma a la tuya.
• Tu semana en palabras (Estadísticas → Resumen): en iPhones con Apple Intelligence (iPhone 15 Pro o más nuevo, iOS 26 o más), un resumen breve de tus últimos 7 días escrito por el propio iPhone. Gratis, sin cuenta, nada sale de tu teléfono. «¿Qué lee la IA?» muestra exactamente las líneas que lee. En otros iPhone la tarjeta no aparece.

Por favor revisa: que el widget se actualice al abrir la app y durante el día; que los botones del recordatorio anoten la sensación correcta (revisa Vitales y energía después); que nada cueste leerse en Oscura o Alto contraste; que el total de agua en Salud coincida con la app después de agregar, editar o borrar una bebida; que el resumen semanal suene fiel a tu semana, nombre con claridad una posible crisis si la tuviste y no diga nada que no esté en tu registro. Si algún resumen suena raro o equivocado, cópialo y envíamelo.
```

**Chinese (Traditional)**
```
本版本新增：
• 小工具：在主畫面或鎖定畫面長按 → 編輯 → 加入小工具 → ZebraPace。顯示今天的步數與你的目標和警戒線。
• 從提醒快速紀錄：開啟快速紀錄提醒（設定 → 提醒與警示）後，長按提醒並點選「痠痛」、「可承受」或「良好」，不必開啟 App 就能記下身體感受；心理狀態會留空。
• 外觀（設定）：淺色、深色或跟隨手機，另有高對比。
• 飲水：連接 Apple 健康後，當天的飲水總量會存入健康（瀏覽 → 營養 → 水）。其他 App 今天紀錄的飲水量會顯示在你的飲水進度條下方，不會加進你的總量。
• 用文字回顧你的一週（洞察 → 概覽）：在支援 Apple Intelligence 的 iPhone（iPhone 15 Pro 或更新機型，iOS 26 以上）上，由 iPhone 本身為你最近 7 天寫的簡短摘要。免費、不需帳號，資料不會離開手機。「AI 會讀取什麼？」會列出它讀取的確切內容。其他 iPhone 不會顯示這張卡片。

請幫忙確認：打開 App 後與一天當中小工具是否會更新；提醒上的按鈕是否記下正確的感受（之後到「生理數據與營養」查看）；深色或高對比下是否有難以閱讀的地方；新增、編輯或刪除飲品後，健康中的飲水總量是否與 App 一致；每週摘要是否符合你的一週、如果有可能的崩潰是否清楚說明，且沒有提到紀錄裡沒有的內容。如果摘要聽起來奇怪或有錯，請複製下來傳給我。
```

**App Privacy for 1.1.2:** no changes needed. Update the privacy policy page before submitting: it now covers the water writing, the on-device weekly summary and the widget.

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
2. A "Sources" link directly on every screen that gives health information: Movement tab: Steps (pacing envelope), "Autonomic signals", the Stand test (POTS / orthostatic hypotension criteria) and "When to stop". Vitals tab: "Soreness or Crash?" and Sleep. Plan tab: "Ready for the next step?" and the fear-of-movement ladder. Insights tab: "How hard your workouts were" (formerly "Energy & METs"). Tapping it shows the sources for that topic and opens each one.
3. Every item in Insights → "Why this app works this way" now shows its sources as tappable links.

The Sources page also states that ZebraPace's step goal and caution line are app defaults rather than clinical thresholds, and that the app is not a medical device and does not diagnose.
```

