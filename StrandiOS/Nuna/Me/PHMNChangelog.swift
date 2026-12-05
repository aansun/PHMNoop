#if os(iOS)
import Foundation

/// What changed in PHMN itself, newest first. NOOP's own release notes stay in `AppChangelog` and are shown under "NOOP history".
enum PHMNChangelog {
    struct Release: Identifiable {
        let version: String
        let title: String
        let date: String
        /// New and enhanced: a new feature or a change to an existing one.
        let items: [String]
        /// Bug fixes.
        var fixes: [String] = []
        var id: String { version }
    }

    struct Expectation: Identifiable {
        let icon: String
        let title: String
        let body: String
        var id: String { title }
    }

    static let releases: [Release] = [
        Release(
            version: "3.2.3",
            title: "A walk keeps its route when iOS closes the app, and the workout screen no longer draws while the app is in the background.",
            date: "December 2026",
            items: [],
            fixes: [
                "**Routes survive an app kill.** A distance session restored after iOS closed the app (a phone call over a backgrounded workout is enough) counted from zero. It now keeps its GPS route and climb, saved as fixes arrive, and the first fix after the gap joins the last saved point, so that stretch counts as a straight line.",
                "**Heart disc and zone ring.** They keep drawing only while the app is in front, and at 30 frames a second. A call over a backgrounded workout used to keep the screen drawing at full load until iOS ended the app.",
            ]
        ),
        Release(
            version: "3.2.2",
            title: "Recovery and Stress each explain themselves, Anya's Strain aim reads right, and Home and the widgets agree on steps and calories.",
            date: "December 2026",
            items: [
                "**Why this score.** Recovery's info button opens a window with how the score sits against your last 30 days and what moved it, each signal with the points it took or gave beside its baseline. It no longer repeats the day's readiness, which could contradict a red score.",
                "**Stress page.** Redrawn with a banded half-circle gauge and a fading marker, and its info button opens a page of its own that explains the reading.",
            ],
            fixes: [
                "**Anya's Strain aim.** The aim on her Home card was converted from the 0 to 21 axis twice, so 14 to 18 read as 2.9 to 3.8, on screen and in what she was told.",
                "**Steps and calories on widgets.** The widgets and Home now read steps (the higher of the strap and Apple Health) and calories (stored figure, then Apple Health, then the estimate) the same way, so a sync no longer moves one and leaves the other.",
                "**Home calories.** A day with no reading shows a dash, as Nutrition does, instead of the last day that had one.",
                "**Gym program page.** The top bar no longer draws over the content when you scroll.",
                "**Meal photos.** A remark such as \"not shown in the photo\" is no longer kept as the portion.",
                "**Body age.** My Dashboard says Body age, not Fitness Age.",
            ]
        ),
        Release(
            version: "3.2.1",
            title: "Anya converses and looks up your own data, learns your food figures, and the nutrition and gym pages are redrawn.",
            date: "November 2026",
            items: [
                "**Anya converses.** She answers what you said, asks when something is missing, and the length follows your message.",
                "**Anya looks up your data.** With the Anthropic provider and data access on, she fetches your days, nights, workouts, body trends, food diary and profile to answer, and the journal, blood pressure and lab results only if you also share patterns and Lab Book. The line under a reply names what was looked up. Claude Haiku 5.5 is the default for a new install.",
                "**About you.** A page for your goals, usual week, equipment, limits and coaching style, which you can edit or clear. Anya can add to it from a conversation and says so.",
                "**Check-ins.** An optional evening reminder, off until you switch it on. It and the workout summary notification open Anya, who writes from your data at that moment.",
                "**Anya on Home.** Her button lists Recovery, sleep, Strain, the suggested session and tonight's bedtime, each with its day, and greets you in a few words that you can switch off.",
                "**Nutrition plan.** The app works out the pace, calories and macros by rule and Anya explains them. It opens in Anya's sheet, where you can ask about it before you apply it.",
                "**Your food figures.** Change the figures on an estimate and they are used the next time for the same food and unit. Nutrition settings lists them, with a way to forget each one.",
                "**Redrawn pages.** Strategy and the gym program pages look like the other detail pages, and pages with a plain title have it centred.",
                "**Strap certificate.** Device Settings shows what the strap last reported about its stored certificate. Only the \"valid\" wording has been seen on a strap so far.",
                "**Body age.** The new design calls it Body age everywhere.",
                "**Smaller photos.** Meal photos and attachments are sent as JPEG.",
            ],
            fixes: [
                "**Energy burned.** Nutrition shows the chosen day's own figure, never one carried from another day, and labels the strap's figure as the whole day's burn.",
                "**One body weight.** A nutrition plan no longer shows two different protein figures.",
                "**Gym programs.** A program shows one duration, opens from Applications, lists its first day on top, wraps long names and can be saved again after a change. An exercise is no longer swapped for one that needs other equipment, and Superman and similar moves count in reps.",
                "**No double entries.** A food, program or lab card in a kept conversation remembers it was used.",
                "**Meal photos.** Removing a photo clears its estimate, a photo with no food is not sent twice, and figures printed on a label or menu are copied.",
                "**Anya's memory.** Ordinary questions are no longer kept as goals and events; those saved that way wait for you to keep or delete them.",
                "**Water.** The page no longer runs off the screen.",
                "**Indonesian.** Anya says \"kamu\", calories read \"kkal\", and her plan uses the same decimal mark as its card.",
            ]
        ),
        Release(
            version: "3.2.0",
            title: "Blood pressure, a new Beat rhythm page, a fuller sleep planner, and pages that open complete.",
            date: "November 2026",
            items: [
                "**Blood pressure.** A page for the readings your cuff saves to Apple Health or that you type in: the latest pair on a gauge, a week and month chart, and what the ranges mean. It is also on Health, in Health monitor, in the quick actions and on My Dashboard. The strap does not measure blood pressure.",
                "**Blood pressure reminder and your data.** A gear on the page sets a morning and evening reminder and Apple Health. \"Your readings and your data\" puts a week of pressure beside your sleep, strain, weight, journal and breathing.",
                "**Beat rhythm.** A new page in the style of Sleep, with Anya, a card under Body clock and a quick action. Anya describes the figures and never names a condition.",
                "**Sleep planner.** My Schedule sets an alarm, mode and goal for each weekday. An experimental early wake, off by default, can buzz the strap in the hour before your wake time.",
                "**Body clock.** Redesigned like the Sleep pages, with the 24-hour dial first and a rhythm card that is easier to read.",
                "**Breathing.** A countdown in step with Anya, a sideways full screen, and tabs you can slide between.",
                "**Live activity.** The dial names your heart rate and shows the zone large, you can swipe between Strain and Heart Rate from anywhere, and a reached target reads Completed.",
                "**Treadmill.** Distance and pace appear after the session, and the live screen says when the distance is still being calculated.",
                "**Smoother pages.** Today, Health and the detail pages come in whole and fade in, instead of filling in card by card.",
                "**Opening screen.** PHMN on black with a turning ring while the app reads your data.",
                "**Support on Ko-fi.** The Ko-fi button under About on More opens the support page in your browser.",
            ],
            fixes: [
                "**Strava treadmill upload.** An indoor session without a route is now accepted by Strava.",
                "**Cards that appeared and vanished.** Opening the app after it was closed no longer shows empty cards or calibration notices before your data is read.",
                "**Strap notice.** \"Strap not in use\" waits longer for the first connection after the app starts.",
                "**Live Activity on a Mac.** The words no longer show as boxes when the iPhone is mirrored.",
                "**Lab Book.** Chart figures no longer run into each other, and a typed blood pressure reading is named correctly.",
            ]
        ),
        Release(
            version: "3.1.3",
            title: "Effort and climb for the activities that come from Apple Health.",
            date: "November 2026",
            items: [
                "**Effort for activities from Apple Health.** An activity from Fitbit, Garmin or another app in Apple Health now shows an Effort worked out by PHMN from your heart rate, the strap's first. Apple's own figure is never used.",
                "**Elevation gain for activities from Apple Health.** The climb comes from the figure the device wrote with the activity when there is one, otherwise from the altitudes of its route, smoothed so a flat walk does not climb.",
            ],
            fixes: [
                "**Empty figures.** An activity imported from Apple Health no longer shows an empty Activity strain or Elev. gain.",
                "**\"Imported from\" line.** It now sits in line with the figures above it.",
            ]
        ),
        Release(
            version: "3.1.2",
            title: "Heart rate for Fitbit and Garmin workouts, naps that are found, and no more double activities.",
            date: "November 2026",
            items: [
                "**Heart rate for workouts from Fitbit and Garmin.** A workout that reaches Apple Health now brings its heart rate: the chart, the average and highest, and the zones. The strap stays first: Apple's heart rate is used only where the strap has none for that time, and it never feeds Strain, Stress or Recovery.",
                "**One activity, one row.** When the strap, a session logged here, Strava and Apple Health all hold the same workout, PHMN keeps one: the strap or what you logged first, then Strava, then Apple Health. The row you keep takes the heart rate, calories or distance it lacks from the others.",
                "**Where it came from.** An activity imported from Strava or Apple Health says so on its page, under the figures.",
                "**Naps found.** Naps of 20 to 90 minutes are now detected, using a clear heart-rate dip and the strap's own sleep reading. Before, only sleeps over an hour and a half were.",
                "**Suggestions after the workout.** An \"Activity detected\" suggestion appears once your heart rate has settled for 30 minutes, so it no longer changes while you are still cooling down.",
                "**Detection learns your habits.** The workout and nap detectors now study your own answers on your phone and are checked against the built-in rules. They change nothing until there is enough of your data to prove they do better. The comparison is in Auto-detect settings, under Detection check.",
            ],
            fixes: [
                "**Double activities.** A workout logged here and the same one from Apple Health no longer show side by side when the two name it differently, such as Treadmill walk and Running.",
                "**Missed naps.** A short daytime nap was never detected, however clear it was on the strap.",
            ]
        ),
        Release(
            version: "3.1.1",
            title: "Breathing you can follow by ear, a battery page, and fixes for sleep edits and the weather location.",
            date: "November 2026",
            items: [
                "**Breathing by ear.** Tones or Anya's voice mark the start, a pause and the end of a session, in every technique including Resonance and Calm me.",
                "**A breath that ends properly.** When the time is up the session carries on to the end of the out-breath, instead of stopping in the middle of a hold.",
                "**Anya after breathing.** She reads the session's heart rate, HRV and stress and says what it did for you in a few warm words. When you keep coming back to the same exercise she offers to make it a favourite, one tap in her sheet.",
                "**Battery page.** A ring with the level, the time left or to full, the average and last charge, and a history chart.",
                "**Activity names stay in English.** Sports and gym exercises read the same everywhere and can be searched.",
                "**Walks and other activities on foot.** The log shows the heart-rate zones under the chart and the steps at the top.",
            ],
            fixes: [
                "**A shortened night now counts.** After the strap was added again, a night you edited (say from 9 hours to 7) kept its old total on Today and in Anya's reading. Both follow your edit.",
                "**Weather location** is more exact, and the place name comes from OpenWeather. An IQAir station far from you is left out.",
                "**Anya does not guess while stress is calibrating.** She says it is still calibrating.",
            ]
        ),
        Release(
            version: "3.1.0",
            title: "Weather and air on Today, an Anya that writes like a coach and knows the forecast, and steps that no longer lose a walk.",
            date: "November 2026",
            items: [
                "**Weather and air.** A one-row card on Today with the sky now, the place, the temperature, the air quality and whether it suits time outdoors. It opens a trend-style page: Weather or Air quality, hours (H) or days (D), the moment on show with a sentence about the feels-like, wind and humidity, and cards on why the weather and the air matter.",
                "**Weather and air keys.** An OpenWeather key and an IQAir key under Data and integrations, each pasted and checked in one step, with a link to get one. Both are needed.",
                "**Anya knows the forecast.** She is told the coming day by part, the best time to train, the days after and which service measured the air.",
                "**Anya in plain paragraphs.** Her note on every page reads as a few full sentences: the reading against your usual, what it most likely means, and one step to take.",
                "**Steps from the better count.** Today and the Steps page show the higher of the strap's count and Apple Health's.",
                "**Naps like Sleep.** The Naps page has the Sleep page's header, day name, stage card and Hours vs. needed card. Deleting asks once and shows one Undo.",
                "**Strap not in use.** While the strap is off, Today hides the battery and says so; pulling to refresh tells you to wear it.",
                "**Charging.** Charging is read from the battery level rising, and the screen shows the time to full.",
            ],
            fixes: [
                "**A strap listed twice no longer splits its day.** Part of the heart rate and steps was filed under an archived row of the same strap, so a walk could be missing from the day's steps and Strain.",
                "**Import from Strava** brings back an activity PHMN uploaded when its workout is no longer in the app.",
                "**Charging animation and estimate** run while the strap charges, and the time left no longer stays at its first figure.",
                "**Distance during an activity** shows two decimals like the summary after it.",
                "**Live Activity clock** shows the whole time before ten minutes, not “9….”.",
                "**Add activity:** moving the start later than 45 minutes ago no longer snaps back to the suggestion.",
                "**“Sleep deleted”** no longer appears three times at once on Sleep and Naps.",
            ]
        ),
        Release(
            version: "3.0.2",
            title: "Strain on the scale you chose, vital signs that agree on every screen, and a Strain & Recovery chart you can read.",
            date: "November 2026",
            items: [],
            fixes: [
                "**Strain target and live ring** follow the Strain scale you chose (0–21 or 0–100). They showed 0–100 beside a 0–21 day.",
                "**Vital signs agree.** The Today card and tile marked a low respiratory rate or resting heart rate, or a high HRV, as out of range while the detail page called it good news. One rule now.",
                "**Skin temperature** from imported data no longer reads “+32.5” with no verdict on the Health monitor; every screen shows the rise from your usual.",
                "**Strain & Recovery chart:** figures no longer land on the day names or on each other. A “−0.0” now reads “0.0”.",
            ]
        ),
        Release(
            version: "3.0.1",
            title: "Live heart rate back where you train, and an Anya that coaches the way the WHOOP app does.",
            date: "November 2026",
            items: [
                "**Anya, coach style.** Her instructions now start as a short, direct coach: the answer first, the figures behind it, one next step. Change or clear them under Anya's instructions.",
                "**Photos and files in the sheet.** The **+** in Anya's sheet adds a photo, a document or a lab file, as in the Anya tab.",
                "**Anya's name opens her settings.** Tap it at the top of the sheet. The Analyzing light now runs round the whole pill.",
                "**Recommended settings, offered once.** A neon card on Home the first time you open 3.0.1, and a short tour of the **+**: tap for shortcuts, hold to choose them.",
                "**5.0 / MG alarm on by default.** It was a switch under Experiments; it now starts on, so the alarm you set on Home buzzes.",
            ],
            fixes: [
                "**Live heart rate on a 5.0 / MG** now shows when you start a workout, during it and in the Health monitor, not only in Breathing.",
                "**Anya food estimates** no longer end in \"couldn't read that as food\" on the on-device model.",
                "**Let Anya use my numbers** lives in Anya settings only, not repeated on the connect pages.",
            ]
        ),
        Release(
            version: "3.0.0",
            title: "Your day in WHOOP's words, redrawn: Recovery, Strain and Sleep, a Body age built from nine habits, and a strap that tells you what it is doing.",
            date: "November 2026",
            items: [
                "**Recovery, Strain, Sleep.** Three scores, three names you already know, and a page behind every number that shows how it is made.",
                "**Body age.** Nine habits, each shown as the years it gives or takes, with a pace of aging on top. Which one costs you most? It replaces the earlier age score and Vitality, and your history is rebuilt the first time you open it.",
                "**A Health tab.** Body age, Health monitor, Stress monitor and Lab Book: the slow things in one place.",
                "**Stress, 0 to 3.** Heart rate and HRV against your own baseline, split into total, outside activity and asleep. It switches on after 14 nights.",
                "**Fairer Strain.** Light and intermittent work finally shows, and a desk day nets almost nothing.",
                "**Home, rebuilt.** Highlights, a Day In Review, tonight's sleep, your journal, your plan and a dashboard that is yours.",
                "**My Plan.** Boost Fitness, Feel Better, Sleep Deeper, your own, or a GLP-1 Companion built from a few questions.",
                "**Journal.** Full screen, Smart log with Anya, and **Use previous answers**, so yesterday does the typing.",
                "**Strength Trainer.** Progress, programs, a photo grid of workouts and a muscle map of what is ready.",
                "**Breathing.** A tab of its own: step-by-step techniques, a breath line to follow and a report after every session.",
                "**Workouts.** Cleaner logs, a zone ring while you move, End and Discard that ask first, and workouts found on Strava offered in Today's activities.",
                "**Lab Book.** Every marker on a ring by status, a page for each, and a step-by-step way to add a result.",
                "**Your strap, in the open.** Battery with a charging animation, **Broadcast heart rate**, a **Strap log** to copy or share, Restart and Test vibration, in one pinned Device Settings page.",
                "**5.0 / MG alarm.** One switch under Experiments, and Home says *Strap not armed* when it is not.",
                "**Off-body reminder.** Ten minutes without the strap on your wrist, and your phone tells you.",
                "**One type scale.** Default, WHP and Flow share the same sizes, and Anya speaks at 16 pt everywhere.",
                "**Anya.** A redesigned sheet, and charts, programs, workouts and breathing exercises come back as cards even when a model names them loosely.",
                "**Widgets.** Four glance widgets and the new PHMN logo family.",
                "**Indonesian.** About 950 more strings, in a casual \"kamu\".",
                "**First run.** The terms and a four-page welcome. Strain starts on 0 to 21, with continuous overnight HRV and workout detection on.",
                "**Feedback on GitHub.** *Share feedback* and *Report a problem* open a new issue with the details filled in. The app sends nothing itself.",
            ],
            fixes: [
                "**Workout detection** no longer offers walks that never reached zone 1, and a deleted suggestion stays deleted.",
                "**Lab Book** counts of 10 or more are no longer cut to an ellipsis.",
                "**Anya** replies that named a block loosely no longer show raw JSON or a stray `>`.",
                "**The alarm card** no longer says *Alarm on* for a 5.0 / MG that was never given the alarm.",
                "**The low-battery banner** keeps its close button, and saving a Strength session no longer leaves a \"No session running\" screen.",
            ]
        ),
        Release(
            version: "2.0.0",
            title: "Charge, Effort and Rest follow the day you pick, Effort shows what builds it, and the resting heart rate is the nightly average everywhere; plus a monitor-style heart-rate card, a simpler Compare and a glass strap-sync card.",
            date: "October 2026",
            items: [
                "**Pick a day, see that day.** Charge, Effort and Rest pages open on the day chosen on Today: the caption, the figures, the activities and the weekly and monthly trend card all follow it.",
                "**Effort, explained.** The rows under the ring are the Effort's own bands: Heart Rate Zone 1–3 (50–80% of your heart-rate reserve), Heart Rate Zone 4–5 (80–100%), everyday movement (the part of the day no workout explains) and Resting Heart Rate, which opens its own page. Touch a bar of the week to see that day. Heart rate also sits under the ring during a live workout.",
                "**Resting heart rate is the nightly average, everywhere.** The day's Effort, calories, workout detection and Charge are all scored against the mean of your main sleep, the figure the app shows, and not the lowest value.",
                "**Heart-rate card as a bedside monitor.** Dark screen, graph paper, a green trace and reading, and a dot that pulses at the pace of your heart. Between two signals it keeps the last trace, dated, until a new one arrives.",
                "**Compare, simpler.** Add metrics from a menu and remove them as chips. Wide axes, and a touch reads every metric's figure for that day on one row. Charge and Rest lines are grey and blue.",
                "**Trends.** *Against the previous period* is two rows with thick bars painted in the Today ring colours. Charge and Effort bars are boxes, and capsules only in Flow; touch a day for its figures, and the page still scrolls from the chart.",
                "**Charts you can touch.** Charge and Rest and Fitness and fatigue read their figures for the day touched, with the date at the right.",
                "**Strap sync on the Lock Screen** is a small glass card: status at the left, chunks and time at the right.",
                "**Steps.** The target line and figure follow the daily target you set under Targets, and the weekly Steps widget shows today's steps under the average.",
                "**Pause first, then end.** End, Discard and Reset appear only while a session or timer is paused, in breathing, the workout card and the interval timer.",
                "**Flow colours.** Warning and alert colours are clearer in Flow, the three-second countdown is readable on every theme, and the figures that appear when you touch the Charge and Effort chart are readable on every theme.",
            ],
            fixes: [
                "**Range and chip agree.** The shaded typical range of a metric is the mean plus and minus one spread, the same line the In range / Above range chip uses.",
                "**Workout Effort backfill** uses your resting heart rate, not a default of 60.",
                "**Charts no longer trap a vertical swipe**, so the page scrolls when a finger starts on a chart.",
            ]
        ),
        Release(
            version: "1.2.0",
            title: "The Flow look, capsule charts for Charge and Effort, a Banner design for the workout Live Activity, a gym session you can change as you go, and gym sessions on Strava with their sets.",
            date: "October 2026",
            items: [
                "**Flow look.** A third style beside Default and WHP: a warm cream-and-berry palette with rounded shapes, Fraunces figures and Plus Jakarta Sans text, following Light, Dark or Automatic.",
                "**Charge and Effort as capsules.** Today and Trends show Charge as capsules and Effort as a line; touch a bar for its figure in any range. The card opens the Charge and Effort page.",
                "**Banner Live Activity.** A second Lock Screen design: the clock, the PHMN mark and the heart rate above; the five zones and two figures below (distance and pace on a route, otherwise steps or calories). Pick it in Optional features, with a preview.",
                "**Gym, as you go.** Preview a program's exercises, replace one for next time or for this session only, start from any exercise, continue on its own after the rest, add custom exercises, and keep the screen on. A session comes back after the app is closed.",
                "**Anya builds a gym program** from a target and your instructions, and **makes custom breathing exercises**.",
                "**Breathing audio.** Off, soft tones, or Anya's voice saying each step; the timer follows the clock.",
                "**Strava for gym.** A gym session goes up as a strength activity with its sets, calories and heart rate; if that is refused, it goes as an activity with the sets in the description.",
                "**Post-workout gym.** Anya's line comes before the photos; Strava and Apple Health are in the three-dots menu.",
                "**Quick actions.** The food button reads *+Catat* (*+Log*), as wide as *+250*; the meal pill has a clear fill.",
            ],
            fixes: [
                "**Light stays light.** Switching to Light in the Nuna look is no longer undone.",
                "**Score rings** keep a full track in every style and theme, and the Body age orb reads on light themes.",
                "**Scrolling** on Today and Trends is smoother, and the tab bar shows only on the main page of a tab.",
                "**The live workout** shows End only while paused, and switches between Effort and Heart rate at once.",
            ]
        ),
        Release(
            version: "1.1.0",
            title: "Nutrition rebuilt around a daily budget and a diary you can fill by telling Anya, a Lab Book in the Nuna style that Anya can fill from a report, a Weight page, and exercise videos.",
            date: "October 2026",
            items: [
                "**Nutrition, rebuilt.** A ring shows what is left to eat today, with eaten and active burn beside it; protein, carbs and fat sit against your targets, and the day's food is listed by meal. Step back through earlier days. The gear holds Strategy, Import CSV and a switch for Anya speaking up.",
                "**Add food.** Tell Anya what you ate in words or with a photo and she estimates each item; type the numbers yourself (calories can be worked out from the macros); or pick from saved and recent foods. Whatever Anya estimates can be edited, item by item, before it is added. A photo goes to the provider you chose only if it can look at pictures; otherwise the iPhone reads food names from it and sends nothing.",
                "**Strategy and the weekly check-in.** Choose a goal weight and a pace and get a daily target and macros from what your body spends, worked out from your food and weight once there are two weeks of both. Once a week the page compares your trend with your pace and suggests a change to the target, which you apply or keep. Anya can also suggest a whole plan from your profile, weight, food, sleep, recovery, training and, if you share it, the Lab Book, shown against the WHO references; nothing changes until you apply it, and you can discard it.",
                "**Anya speaks up on Nutrition** when the day runs over or short of your target, or protein lags; when you are already over there is no Add button to mislead.",
                "**Quick add on Today.** The + sheet shows today's food against the target with an Add food button, and *Log food* is a quick action you can choose.",
                "**Lab Book in the Nuna style.** A summary ring of the markers inside their range, the ones outside it, then a card per marker with the date, status, change and a bar that shows the reading against the range from your own report. Each marker has its own page with a gauge, the readings over time with their numbers, what the numbers say in words, a comparison with a wearable signal, and a dropdown in the header to move between markers. Weight and waist use the WHO reference when your report gives no range.",
                "**Add a result.** One sheet to type a result or import a file: a CSV template you can download and fill in (with range and note), any date, marker, value, unit CSV, a WHOOP biomarker export, or a FHIR file from a lab.",
                "**Anya can fill the Lab Book.** Tell her your results or attach a report (PDF, CSV or FHIR) and they come back as a card to check; CSV and FHIR files are read on the phone without being sent anywhere.",
                "**Weight page and card.** Weight is a card in Your cards and in Key metrics, and opens a page with the trend, BMI and waist, and body composition when Apple Health has it.",
                "**Gym exercise demos.** An exercise with an animation has a small switch to a video of it; one with no animation opens straight to the video, and only the player is shown. The GIF option is gone.",
                "**Gym tab** has Anya at the top, programs grouped in one card with a group dropdown, a muscle map with a link to more details, sets per muscle with body thumbnails, and a history that starts the week on Monday.",
                "**State chips** are their own section on Today, and chips for important information have a tinted background.",
            ],
            fixes: [
                "**The live workout** opens its summary after End, shows distance and pace on the treadmill and for GPS runs, keeps its session bar on every tab, and the heart beats in the colour of the zone.",
                "**The Effort ring moves during a live workout.** It used to stay still until the session ended.",
                "**Indonesian translations** were completed across the screens added in this release and the ones before it.",
            ]
        ),
        Release(
            version: "1.0.0",
            title: "Gym summary redesigned, tappable explanations on Today, a Trends header that pages through your history, and fixes for workouts that lost their targets when the app was away",
            date: "October 2026",
            items: [
                "**Gym summary, redesigned.** The page opens with the date and program, the Activity Effort with its 30-day average and the cardio and muscular share beside it, then key statistics for lifting (volume, sets, reps, duration, heart rate, calories). Two tabs below: **Exercises**, where each exercise opens to its sets, its record and its demo, and **Heart rate zones**, with the curve and the zones. Save as program, Edit sets and Delete are in the three dots.",
                "**The chips under the rings explain themselves.** Tap Solid, Last night, Calibrating or No data to see why Charge is in that state, what to do, and what the green, yellow, red and grey dot mean. Tap Push, Maintain or Rest to see the signals behind your readiness, each with its figure and flag.",
                "**Trends pages through your history.** Week, month, six months and year now sit beside the title with a date stepper under them, the same controls as every metric card, and the arrows move to earlier periods.",
                "**Key metrics tiles** use the vital signs design: icon and label, the value, and the change as a chip beneath. With trend lines on, every tile is the same height.",
                "**Early warning** no longer takes a card on Today. It arrives in the notifications bell once a day per level, Anya adds one short line, and the full page is still in quick actions.",
                "**What's new** follows the latest GitHub release by itself, and shows each release in two groups, New / Enhancement and Bug Fixing.",
                "**More room in the target sheet**, between the effort figures, the bar and Anya's line.",
                "**Demo data** includes a finished gym session, so the gym screens can be looked at without logging one.",
            ],
            fixes: [
                "**Targets survive the app being away.** After a few minutes in another app, iOS can end PHMN; the workout was restored but its time, distance and zone targets were lost, so the strap stopped buzzing and the audio coach went quiet. The targets are now saved with the workout and come back with it.",
                "**\"Start workout\" is not said twice.** A workout picked up after the app was reopened no longer announces its start again, and a time target already passed is not announced a second time.",
                "**The screen stays on during a live workout** after you lock the phone or visit another app. The setting is asked for again every time the app comes back, and a finished Strava or Oura task no longer releases it.",
                "**The summary opens at once** after End and save, instead of waiting on a *Saving activity* page.",
                "**Metric tiles no longer shift** when one has no history yet, and the figures of the Effort rows (such as Strength training time) line up with the rest.",
            ]
        ),
        Release(
            version: "0.1.3",
            title: "A new Effort target for an activity, a heart rate that beats in its zone colour, treadmill on Strava, and a clearer night.",
            date: "October 2026",
            items: [
                "**Effort target, redone.** Choose Time or Distance (one of them, or neither) and, with either or alone, a heart-rate zone. The sheet shows Effort now, the target and the day after it, against the range that suits today. Time starts at 30 minutes; distance has 3, 5, 10, 15, half marathon and marathon. Anya's session for today is the default and sits in one line at the bottom.",
                "**Heart rate as a beating disc** in the colour of the zone, on the start screen and on the live Heart rate tab. The zone bar dims the zones you are not in.",
                "**Workout summary in a new order**: date, Effort and duration, the map, the key statistics, the heart-rate curve and the zones. Tap a zone and its stretches light up on the curve, at their time and length. Photos and how it felt come last.",
                "**Treadmill on Strava** goes up as a Run or a Walk marked indoor, not as a Virtual Run, and the file says treadmill. With no distance measured, one is estimated from steps and height. **Edit activity** on a saved session lets you set the distance, the time and more after the fact.",
                "**Rest**: the wake-ups card is folded into Efficiency as *Brief awakenings*.",
                "**Activity settings** on the start screen has a shortcut to the audio coach.",
                "**Weather and air** (OpenWeather and IQAir, your own keys, off by default). Anya reads them on Today, in her suggestion for a session and after you train; the daily brief takes them into account too. Only your place, rounded to about a kilometre, is ever sent.",
                "**Steps this week widget**: the week's total, a bar per day, and dashed lines for your average and your target.",
                "**The Anya sheet** shows the headline and the detail as one paragraph, with a little colour for good and bad news, and has Read and Ask tabs; each sheet keeps its own conversation. The Anya tab is tidier.",
                "Anya reads the day with the time of day, the session the Plan card suggests and the journal factors behind a poor night.",
            ],
            fixes: [
                "**Rest**: the sleep need now adds your sleep debt when no stored need exists (it showed 0 before).",
                "**The daily Anya brief** no longer waits for the Anya tab: it is armed when the app opens and made when its time has passed.",
            ]
        ),
        Release(
            version: "0.1.2",
            title: "Gym becomes a module of its own, with an audio coach, Hevy and Strava, and a Today that lists the day.",
            date: "October 2026",
            items: [
                "**Gym is its own tab** in Workouts (Workout, Gym, Insight). Programs, which you can group into folders; a full-screen session in the style of Hevy with sets, weight, reps, RPE, a rest timer and a tone when the rest ends; and a library of 876 exercises with photos and the muscles each one works. A body map shows which muscles are trained and which are still tired. Every way into Gym opens that tab.",
                "**A program has its own page**: the whole name, the exercises and what they add up to, **Start** at the bottom and a menu to edit or delete. The session reads *Program gym*, or *Gym* when it has no program.",
                "**Audio coach** in the workout settings: spoken cues for heart-rate zones and distance, with a test button that says what the phone did.",
                "**Hevy, read only.** Import your workouts and routines with your own API key. Nothing is ever written to Hevy; the Hevy API is part of Hevy Pro.",
                "**Gym on Strava.** A gym session you log in PHMN can go to Strava (by hand, or automatically). Sessions that came from Hevy or Apple Health never do. Bring your own Strava key; it needs a Strava premium account.",
                "**Today lists the day.** One card with the night's sleep and every workout in the order they happened, each opening its own detail. Anya stays on Today after a workout instead of disappearing for an hour. Key Metrics and Your cards keep their title and buttons inside the card, and *Detailed tiles* now draws the trend lines.",
                "**Health › Body has a Training section** with the last seven days, the load balance and a way into Workouts. Mood check-in is left to Today and the journal.",
                "**Water, in the same look as Steps**: a W / M / 6M trend with the goal as a dashed line. The amount the water button adds is set in Customize quick actions.",
                "**Cleaner tabs and controls.** Page tabs are underlined, and settings and edit controls are plain icons.",
            ],
            fixes: [
                "Starting a gym session from a sheet opens it at once.",
                "Finishing or discarding no longer leaves a *No session running* screen, and the Live Activity ends with the session.",
                "The Effort of a gym session is the same on Today and in its detail.",
                "A gym start no longer disappears when it is begun from Quick actions.",
            ]
        ),
        Release(
            version: "0.1.1",
            title: "Workout detail, rebuilt around the session",
            date: "October 2026",
            items: [
                "**One layout for every sport.** A saved session reads the same way: when it ran and the Effort it added, Anya's line, the map when a route was recorded, a summary that fits the sport, the heart-rate curve, the zones, photos, how it felt, and Strava. Runs, rides and swims lead with distance and pace or speed; classes and court sports with time, calories and heart rate; gym sessions with volume, sets and each exercise.",
                "**Zones you can read.** Each zone has its bpm range, minutes, share and a bar sized against your longest zone.",
                "**Review a session.** Slide to say how it felt, add photos as a carousel, and see where it stands with Strava (the logo, ticked when uploads are automatic). Photos and answers stay on the phone.",
                "**Pin up to 8 workouts** to Start a workout. Tap Edit to choose, or press and hold any workout.",
                "**Anya cards open on their own line.** Tapping a card with a figure in it opens the sheet about that figure, not a general read. The explain button no longer carries an icon.",
                "**Today's Anya card with an action** puts the words across the full width and a small translucent button under them.",
            ]
        ),
        Release(
            version: "0.1.0",
            title: "The first PHMN, rebuilt around reading your day",
            date: "October 2026",
            items: [
                "**Nuna design.** Today, Health, Trends, Anya and Me are redrawn, in two styles (Default and WHP). Charge, Effort and Rest stay pinned as rings at the top of Today, and every metric opens one card with a W / M / 6M switch.",
                "**Anya follows your day.** The card on Today shows the morning plan with today's Effort target, the session while it runs, what a finished session earned against the target, a rest note once the target is met, and a journal prompt after 20:00.",
                "**Deep timeline.** A signal dropdown, your sleep and workouts marked on the day, and the latest reading at the right edge. Pinch to zoom, hold and drag to read.",
                "**Stress.** Today shows the last hour's average, an arrow against your own baseline, the day's high-stress time and the curve with the latest reading on it. The all-day chart carries the peak, the lowest and the latest, and hold-and-drag reads any hour.",
                "**Journal.** A week strip, check or cross answers, steppers, your own questions, an evening reminder and a link to the Mood check-in.",
                "**Me.** Settings are grouped, search reaches the individual setting (try \"live activity\"), and the ones you opened last are listed.",
                "**Widgets and Live Activities.** Score, Vital sign, Heart rate, Stress, Anya, Steps and Rings, and Live Activities for workouts, lift sessions and strap sync.",
                "**Anya on a metric screen** reads that metric: the latest reading, against the day before and against your own average, with questions about it.",
                "**Footnotes.** \"What affects it\" and \"How it's calculated\" are quiet notes at the foot of a detail screen.",
            ]
        ),
    ]

    static let expectations: [Expectation] = [
        Expectation(
            icon: "person",
            title: "A personal project",
            body: "PHMN is built around how I read my own day. It may not fit yours, and nothing here is a promise."),
        Expectation(
            icon: "checkmark.seal",
            title: "Built on a proven engine",
            body: "Strap protocol, storage and sleep staging come from the open-source engine PHMN is built on (see Open source licenses). Strain, Stress and the Body age are PHMN's own readings, written up in the calculation notes. WHOOP 4.0 is the tested path; 5.0 and MG are newer."),
        Expectation(
            icon: "hourglass",
            title: "Scores build over a few nights",
            body: "Live heart rate is instant. Recovery, Strain and Sleep sharpen as PHMN learns your baseline over your first nights of wear."),
        Expectation(
            icon: "lock.shield",
            title: "Everything stays on this iPhone",
            body: "No account, no cloud. Everything shown is an estimate, not medical advice, and PHMN is not affiliated with WHOOP."),
    ]
}
#endif
