# Oomph-it! Research and Product Blueprint

**Status:** Research synthesis, competitive assessment, and v1 build specification  
**Date:** December 2026  
**Prepared for:** Solo founder  
**Product in one sentence:** One adaptive training program that follows you across gym, home, and travel, and intelligently substitutes exercises when your equipment or location changes.

---

## 1. Executive summary

### The verdict

The concept is valid, timely, and differentiated enough to build. The current three-codebase scaffold is not a product yet; it is a clickable demo of the wedge. The research supports a focused mobile-first product built around three underserved jobs:

1. **"Keep my program working when my location or equipment changes."**
2. **"Tell me exactly what to do today, without decision fatigue."**
3. **"Make me feel capable, not intimidated, whether I am in a hotel room or a crowded gym."**

The strongest defensible positioning is **training continuity**: a single program and progression history that adapts across full gym, home, hotel/travel, and zero-equipment situations. Most competitors are gym-first, home-first, or class-first. Fitbod has equipment and travel profiles, but the workflow is clunky and the app is expensive with no free tier. Hevy is a logging-first social app. Nike Training Club is content-first. None owns "my program follows me" as a brand promise.

### The five strategic bets

1. **Location continuity, not a bigger exercise library.** Win the moment a user opens the app in a different place and gets a real workout that preserves their program.
2. **Intent-preserving substitutions, not random swaps.** When a machine is occupied or equipment is missing, replace the movement pattern and stimulus, adjust load/volume, and explain why.
3. **Beginner confidence.** Roughly half of people report gym intimidation; first-timers report even more. Design for the person who does not know what to do when the bench is taken.
4. **Offline-first and fair pricing.** Connectivity complaints appear in about 18% of negative reviews and pricing complaints in about 31% in a 30,000-review analysis. These are product decisions, not nice-to-haves.
5. **Small, curated, correct content.** 120 to 180 excellent exercises and a few excellent programs beat 1,600 mediocre entries and unreliable API results.

### The five things to cut from the current plan

1. **Do not ship three clients.** Flutter app plus Next.js app plus Laravel API is a maintenance trap for one person. Pick one client platform.
2. **Do not use ExerciseDB/YouTube as the core runtime dependency.** Seed a curated database. Use third-party APIs only as enrichment, not as the product.
3. **Do not claim "12 ready routines" before a real generator exists.** Fake personalization destroys trust.
4. **Do not build social feeds, live classes, AI form analysis, nutrition, or wearables in v1.** They do not validate the wedge.
5. **Do not use a hard paywall at install.** The data favors value-first activation; this category lives or dies on retention.

### Recommended v1

- **Client:** Flutter app for Android first, iOS second. Next.js only as a marketing and SEO site.
- **Backend:** One API. Keep Laravel only if you are already productive in PHP; otherwise Supabase (Postgres, auth, storage, edge functions) removes operational burden.
- **Content:** 150 curated exercises, 8 equipment profiles, 3 goals, 3 levels, 15/30/45-minute sessions.
- **Core loop:** 60-second setup, one-tap workout, set logging and rest timer, location switch, substitution, progress, offline current week.
- **Monetization:** Free core plus annual-first Pro; no ads; regional pricing.

### Target outcomes for the first 90 days after launch

- 40%+ of new users complete a workout within 24 hours.
- Median time to first workout under 2 minutes.
- Day-7 retention 20%+, Day-30 retention 8-12% (category benchmarks are 3.5-8%).
- 2.5+ completed workouts per weekly active user.
- 3-5% download-to-paid, with annual plans at 60%+ of new subscriptions.
- WCAG 2.2 AA verified on core flows.
- App rating 4.5+ and crash-free sessions 99.5%+.

---

## 2. Evidence base and confidence

This blueprint synthesizes published industry research and product data available as of December 2026. Where a figure comes from a secondary summary, treat it as directional and verify before using it in investor or partner materials.

| Source | What it tells us | Confidence |
|---|---|---|
| ACSM Worldwide Fitness Trends 2026 (survey of 2,000+ professionals) | Top trends: wearables; older-adult programs; weight management including GLP-1-era muscle preservation; mobile exercise apps; balance/flow/core; mental health; traditional strength; data-driven training; adult recreation/sport clubs; functional fitness | High for trend direction |
| ACSM 2025 trends | Wearables #1, mobile exercise apps #2, older adults #3, weight loss #4, strength #5 | High |
| ACSM via secondary summary (Kinesiology Kris) | Mobile exercise apps had 345M users and 850M downloads in 2024 | Medium; verify original |
| Straits Research, Reports and Data, SNS Insider, USD Analytics | Fitness app market roughly USD 11-12B in 2025, growing 11-15% CAGR toward USD 24-38B by the early-to-mid 2030s | Medium; market reports vary |
| AppsFlyer / Adjust via Business of Apps and Wellness Zenith | Day-30 retention 3.5% (AppsFlyer) to 8% (Adjust); D1 around 27%; activation 26% D1 to 10% D28; annual subscription retention ~33%; average 4 minutes/day | Medium-high; benchmarks vary by cohort |
| RevenueCat State of Subscription Apps 2025 and 2026 editions | Health and fitness median trial-to-paid ~39.9%; freemium download-to-paid ~2.18% within 35 days vs 12.11% for hard paywalls; revenue per install ~USD 0.44 at D14 and 0.63 at D60; annual plan year-one retention ~28-31%, monthly ~9%; ~30% of annual plans cancelled in first month; 2026: 17-32 day trials converted 42.5% vs 25.5% for trials of 4 days or less | High for benchmark ranges; selection effects apply |
| AppReviewLens analysis of 30,000+ fitness app reviews | 18% of negative reviews mention connectivity; 31% mention pricing; top gaps: offline, equipment-aware plans, realistic progress, affordable premium | Medium; vendor analysis, but consistent with category complaints |
| Gym intimidation survey roundups | About 50% of Americans report gym intimidation; 60% of first-timers; 32% next to fit people; 39% find lifting intimidating; 65% of women reportedly avoid the gym over judgment fears | Medium-low; secondary compilations, varying methodology |
| Luxury Travel Magazine / Insight Trends World; Tatler Asia; hotelgyms.com | Travel disrupts routines; hotel gyms are inconsistent; 90% of high-net-worth travelers reportedly schedule workouts on every trip; travelers actively seek apps and hotel-gym information | Medium; luxury segment skews high |
| Hevy vs Fitbod comparison (updated November 2026) and competitor pages | Fitbod USD 15.99/mo or 95.99/yr, no free tier, 1,600+ exercises, adaptive generation, partial offline; Hevy USD 2.99/mo, 23.99/yr, 74.99 lifetime, free tier, near-full offline, 18M+ users, social logging | High for published prices/features; may vary by region |
| WCAG 2.2, Apple Human Interface Guidelines, Material Design 3, WHO disability statistics | Accessibility, platform conventions, and inclusive design requirements; about 1.3B people (16%) live with significant disability | High |

**Research caveat:** The user base, geography, and willingness to pay are not yet known. The validation plan in section 12 is designed to replace borrowed research with first-party evidence in two weeks at near-zero cost.

---

## 3. Market analysis

### 3.1 Market size and growth

- Global fitness app revenue is estimated at roughly **USD 11-12B in 2025**, with forecasts of **11-15% CAGR** and a market of **USD 24-38B by the early-to-mid 2030s**.
- The category is not winner-take-all, but it is crowded and retention-poor. Distribution and habit design matter more than feature count.
- Mobile exercise apps rank **#4 in ACSM's 2026 trends** (and #2 in 2025), confirming sustained demand.

### 3.2 Demand drivers

1. **Strength training is mainstream and durable.** ACSM ranks traditional strength training #7 in 2026; functional fitness #10. Messaging has shifted from aesthetics to metabolic health, bone density, and independence.
2. **Older adults are the fastest-growing fitness audience.** ACSM ranks older-adult programs #2 for 2026. Balance, mobility, and fall prevention are compelling needs.
3. **Weight management in the GLP-1 era.** ACSM ranks exercise for weight management #3. Resistance training to preserve lean mass is a new, urgent job to be done.
4. **Mental health is a primary motive.** ACSM ranks exercise for mental health #6; surveys cited in trend coverage say most exercisers cite mental and emotional well-being ahead of appearance.
5. **Hybrid life is normal.** People train in multiple places: home, commercial gym, hotel, outdoors. Travel and relocation break single-location apps.
6. **Wearables and data-driven training.** ACSM ranks wearables #1 and data-driven training #8. Users increasingly expect their training to respond to recovery and history, not a static PDF.
7. **Mobile convenience.** Hundreds of millions of users and downloads; average health/fitness app usage is only about four minutes per day, so the product must deliver value fast.

### 3.3 Headwinds

1. **Retention is brutal.** D30 retention is often 3.5-8%; activation falls from about 26% on day one to 10% by day 28. Most downloads do not become habits.
2. **Subscription fatigue and pricing anger.** About 31% of negative reviews mention pricing. Users resent paying for features they do not use.
3. **Content and media costs.** Exercise video and image licensing is expensive; user-generated or scraped content creates legal risk.
4. **Trust and safety.** Injury liability, medical claims, privacy of health data, and beginner misuse are real risks.
5. **Crowded competition.** Fitbod, Freeletics, Hevy, Nike Training Club, Peloton, Apple Fitness+, Ladder, Future, Boostcamp, Strong, Calistree, SmartGym, and free bodyweight apps all compete for attention.
6. **AI hype and feature parity.** "AI workout generation" is becoming table stakes; differentiation must come from execution, continuity, and trust.

### 3.4 Implications for Oomph-it

- The market does not need another generic exercise library or class library.
- The winning wedge is a **specific, painful, recurring situation**: your training environment changed, and your app either adapts or wastes your session.
- The product must be **fast to first value**, **offline-tolerant**, **affordable**, and **beginner-safe**.
- Retention features must be designed into the core loop, not bolted on: visible progress, streaks, reminders, comeback flows, and a reason to open the app on a travel day.
- The brand should be **energetic but not bro-y**, **confident but not medical**, and **inclusive without being vague**.

---

## 4. Customer insight synthesis

### 4.1 Primary personas

#### Persona A: The Frequent Traveler
- **Profile:** 28-45, consultant, salesperson, remote worker, or digital nomad; travels 2-10 times per month; values fitness for energy and identity.
- **Situation:** Hotel gym has three machines and no barbell; airport delays; different time zones.
- **Pains:** Programs assume a fixed gym; hotel gym information is unreliable; loses progress after every trip; no time to research local gyms.
- **Jobs:** "Give me a 25-minute workout with what this hotel has." "Keep my program and progress intact." "Work offline on a plane or in a basement gym."
- **Success:** Opens app, picks "Travel," sees a workout matched to the hotel equipment in under 30 seconds.
- **Willingness to pay:** High if it protects continuity and saves time.

#### Persona B: The Home Starter
- **Profile:** 22-40, beginner or returning; trains in a small apartment or living room; has dumbbells, bands, or nothing.
- **Situation:** Intimidated by gyms and crowded places; budget-conscious; inconsistent routine.
- **Pains:** Apps assume a full gym; home content is random and repetitive; no idea how to progress; equipment purchases feel wasteful.
- **Jobs:** "Tell me what to do with what I have." "Help me get stronger without a gym." "Make it short enough to actually finish."
- **Success:** Completes a 15-20 minute session at home, sees progress next week.

#### Persona C: The Gym Beginner
- **Profile:** 18-35, first 3-12 months of training; gym membership but low confidence.
- **Situation:** Crowded peak hours; machines occupied; fear of judgment; conflicting advice online.
- **Pains:** "What do I do if the bench is taken?" "Am I doing this right?" "Everyone looks like they know what they are doing."
- **Jobs:** "Give me a plan and a backup plan." "Show me the movement." "Help me not feel stupid."
- **Success:** Completes a session without abandoning it because equipment was unavailable; knows why the substitute works.

#### Persona D: The Returning Lifter
- **Profile:** 30-50, trained before, stopped due to work, kids, injury, or travel; wants to restart without ego.
- **Situation:** Knows exercises but lacks structure; needs to scale load and volume; may have minor limitations.
- **Pains:** Programs are too advanced; restarting causes soreness and discouragement; no deload logic.
- **Jobs:** "Ease me back in." "Preserve my strength." "Adapt around my knee/shoulder/back."
- **Success:** A 4-week ramp with clear effort targets and substitutions.

#### Persona E: The Active Ager
- **Profile:** 55-75, wants independence, balance, and strength; may be new to resistance training.
- **Situation:** Joint sensitivity; fear of falling; gyms feel youth-oriented; needs clear, low-impact progressions.
- **Pains:** Content is too intense or patronizing; accessibility is poor; no guidance on modifications.
- **Jobs:** "Help me stay independent." "Keep my bones and muscles strong." "Show me safe variations."
- **Success:** Two sessions per week, better balance and confidence; large text and clear cues.

#### Persona F: The Budget-Conscious Student
- **Profile:** 16-25, price-sensitive, phone-first, data-conscious.
- **Situation:** Shared gym, limited equipment, irregular schedule.
- **Pains:** Subscriptions are too expensive; free apps are ad-heavy or low quality; offline is unreliable.
- **Jobs:** "Give me a genuinely useful free tier." "Work without data." "Don't nickel-and-dime me."
- **Success:** Uses the free tier weekly and upgrades when the value is obvious.

### 4.2 Jobs to be done, ranked

1. When my location or equipment changes, I want my program to adapt so I can keep training without starting over.
2. When I open the app, I want today's workout already decided so I do not waste willpower choosing.
3. When a machine or piece of equipment is unavailable, I want a safe, equivalent alternative so my session does not collapse.
4. When I am a beginner, I want clear form cues and realistic effort targets so I feel competent and safe.
5. When I am busy or traveling, I want a short, effective session I can do offline.
6. When I train consistently, I want to see proof of progress so I keep going.
7. When I miss time, I want a sensible comeback plan rather than guilt or a restart from zero.
8. When I pay, I want a fair price for features I actually use, with easy cancellation.

### 4.3 Pain points, ranked by evidence

| Rank | Pain | Evidence | Product response |
|---|---|---|---|
| 1 | Programs assume a fixed gym/equipment | Review-mining gap; Fitbod's own travel guides; hotel-gym content | Multi-location profiles and continuity engine |
| 2 | Poor offline behavior | 18% of negative reviews mention connectivity | Offline-first current week and downloaded media |
| 3 | Too expensive / poor value | 31% of negative reviews mention pricing | Free core, fair annual price, regional pricing, easy cancel |
| 4 | Decision fatigue and unclear next step | Category norm; average 4 min/day | One-tap Today workout and "ready to start" |
| 5 | Beginner intimidation | 50-60% report gym intimidation | Beginner-safe plans, form cues, substitutions, no judgment |
| 6 | Weak progress visibility | Review-mining gap | Automatic PRs, volume trends, consistency view |
| 7 | Restarting after a break | Category norm | Comeback/deload logic and streak repair |
| 8 | Travel disruption | 90% of luxury travelers schedule workouts; hotel gym inconsistency | Travel mode and hotel-gym templates |

### 4.4 Moments that matter

- **First 60 seconds after install:** Can I understand the promise and get a plan without an account?
- **First workout:** Can I finish it without confusion, and does it feel tailored?
- **First location switch:** Does the app actually adapt, or does it dump me into a generic library?
- **First occupied machine:** Does the substitution feel intelligent and safe?
- **First missed week:** Does the app welcome me back or shame me?
- **First paywall:** Does the price feel fair for the value I have already experienced?
- **First travel trip:** Does the app work offline and in a tiny hotel gym?

### 4.5 Underserved segments

- Travelers and hybrid workers.
- Home users with minimal equipment.
- Gym beginners and returning lifters.
- Older adults and people with mobility limitations.
- Budget-conscious users in emerging markets.
- People with disabilities (about 16% of the world population) who are often excluded by fitness UI.

### 4.6 Anti-personas (do not optimize for them in v1)

- Advanced powerlifters who need meet prep and precise periodization.
- Bodybuilders who want exhaustive exercise databases and macro tracking.
- Class-first users who want live or on-demand instructor-led sessions.
- Users who want a human coach relationship.
- Users who want a social network first and training second.

---

## 5. Competitive analysis

### 5.1 Landscape

| Product | Positioning | Pricing (published, varies) | Strengths | Weaknesses relevant to Oomph-it |
|---|---|---|---|---|
| **Fitbod** | Algorithmic strength training based on equipment, history, recovery | USD 15.99/mo; 95.99/yr; no free tier | 1,600+ exercises; adaptive generation; equipment profiles; recovery-aware; established brand | Expensive; no free tier; one session at a time with little program visibility; travel workflow requires manual profile switching; partial offline |
| **Hevy** | Fast logging, routines, social community | Free tier; Pro 2.99/mo, 23.99/yr, 74.99 lifetime | 18M+ users; near-full offline; 2-tap logging; social feed; Trainer program generation; excellent value | Logging-first, not continuity-first; exercise library smaller (450+); program generation requires Pro; no multi-location identity |
| **Freeletics** | AI coach for bodyweight, gym, and HIIT | Roughly USD 40-100/yr depending on plan | Strong brand; bodyweight and gym; habit coaching; video guidance | HIIT/coach-first; equipment continuity not the core promise; less strength-logging depth |
| **Nike Training Club** | Free/premium classes and programs | Free core; premium subscription | Brand, production quality, breadth, free access | Content-first; not equipment/location continuity; limited strength progression |
| **Peloton App** | Instructor-led classes and programs | Subscription | Production quality, community, equipment integration | Hardware/class-first; not adaptive programming around your equipment |
| **Apple Fitness+** | Apple-integrated classes | Subscription | Ecosystem, watch integration, production | Apple-only; class-first; no travel/equipment continuity |
| **Future** | Human coach plus app | High monthly fee | Accountability, personalization | Expensive; not solo-friendly pricing |
| **Ladder** | Coach-led team programs | Subscription | Structure, community, accountability | Fixed programs; less equipment adaptation |
| **Boostcamp** | Coach-authored programs plus tracking | Free + Pro | Quality programs, value, strength focus | Program library, not location continuity |
| **Strong** | Simple workout logging | Subscription | Fast logging, clean UI | No adaptive generation; limited guidance |
| **Calistree** | Bodyweight progression | Subscription | Skill trees, bodyweight depth | Not gym/equipment continuity |
| **SmartGym** | Equipment-based routines | Subscription | Apple ecosystem, equipment profiles | Smaller ecosystem; not travel-first |
| **Home Workout apps** | Free bodyweight routines | Free/ads | Distribution, simplicity | Generic, ad-heavy, weak progression |
| **TravelTone / hotelgyms.com** | Hotel gym discovery/content | Free/affiliate | Validate travel pain | Not a training program |

### 5.2 Feature matrix

| Capability | Fitbod | Hevy | Freeletics | Nike TC | Oomph-it target |
|---|---|---|---|---|---|
| Equipment-aware generation | Yes | Yes (Trainer) | Yes | Partial | Yes |
| Multiple saved locations/profiles | Manual profiles | No | No | No | **Yes, first-class** |
| Continuity of same program across locations | Partial | No | Partial | No | **Yes, core promise** |
| Intent-preserving substitutions | Partial | Manual | Partial | No | **Yes, explained** |
| Beginner confidence/education | Medium | Medium | High | High | **High** |
| Offline workout + media | Partial | Near-full | Partial | Partial | **Full current week** |
| Fast logging | Yes | Excellent | Medium | No | Excellent |
| Progress/PRs | Yes | Excellent | Medium | Basic | Strong, simple |
| Social/community | Limited | Excellent | Some | Some | Lightweight later |
| Free tier | No | Yes | Limited | Yes | Yes |
| Fair price | Low | High | Medium | High | High |
| Accessibility depth | Unknown | Unknown | Unknown | Unknown | **Differentiator** |
| Travel mode | Manual | No | No | No | **Yes** |

### 5.3 Where competitors are weak

1. **Continuity is manual.** Fitbod can change equipment, but users must manage profiles and the program identity is not marketed around "follows you anywhere." Other apps assume one gym.
2. **Substitutions are shallow.** Most apps let you swap exercises, but few explain equivalence, adjust load/volume, or preserve the training intent.
3. **Offline is partial.** Even strong apps lose videos, history, or trends offline. Travelers and basement gyms suffer.
4. **Pricing resentment is widespread.** Premium apps are expensive and bundle features users do not want.
5. **Beginner experience is still weak.** Libraries and advanced programs assume knowledge. Gym intimidation is common.
6. **Accessibility is largely ignored.** Few fitness apps publish conformance or design for screen readers, motor limitations, or older adults.
7. **Progress is either too simple or too demanding.** Users want automatic insight without manual measurement overload.

### 5.4 The defensible wedge

**"Your program follows you."**

Oomph-it is not an exercise library, a class app, or a social network. It is a continuity layer for training:

- One program with a stable identity across locations.
- Location-specific equipment inventories.
- A substitution graph that preserves movement pattern, target stimulus, and progression.
- Offline-first execution.
- Beginner-safe coaching and transparent progress.
- Fair pricing and accessible design.

The moat is not a feature that can be copied in a weekend; it is the **curated movement ontology**, the **location/equipment graph**, the **user's progression history**, and the **trust built through safe, honest coaching**. Over time, usage data improves substitutions and recommendations.

### 5.5 Positioning statement

For people who train across gyms, homes, and travel, **Oomph-it!** is the adaptive training app that keeps one program and one progression going wherever you are. Unlike gym-first apps that break when equipment changes, Oomph-it automatically adapts exercises, load, and volume to what you actually have, with beginner-safe guidance and offline access.

**Brand line:** Move. Sweat. Thrive.  
**Functional hook:** One program. Every location.  
**Supporting proof:** "Your plan adapts. Your progress stays."  
**Personality:** Energizing, direct, encouraging, credible, inclusive, never shaming.

**Naming note:** "Oomph-it!" is memorable but punctuation and spelling create search friction. Keep it as the brand display name and put functional keywords in the store subtitle and metadata. Check trademark availability in target markets before investing in brand assets.

### 5.6 Pricing strategy

**Recommended model: free core plus annual-first Pro.**

- **Free:**
  - Onboarding and one active program.
  - Two location profiles.
  - Workout player with set logging, rest timer, and substitutions.
  - Basic progress and history.
  - Offline current week.
  - Exercise library.
- **Pro:**
  - Unlimited programs and locations.
  - Travel packs and hotel-gym templates.
  - Advanced substitutions and load adjustments.
  - Full progress analytics and data export.
  - Wearable/health integration.
  - Custom exercises and program customization.
- **Price:**
  - Global: USD 4.99/month or USD 29.99/year.
  - Regional/PPP: equivalent of USD 9.99-14.99/year in lower-income markets.
  - Founding lifetime: USD 79 for early supporters, capped.
- **Trial:** 14-17 days after the user completes 2-3 workouts, not at install. RevenueCat data associates longer trials with higher conversion, but selection effects apply; test.
- **Paywall principles:** show the value already received, annual default with monthly option, clear cancellation, no fake countdowns, no hidden renewal.
- **Why not hard paywall:** hard paywalls convert a higher share of downloads but create a smaller top of funnel and more pricing resentment. For a solo, word-of-mouth-dependent product, a useful free tier is a distribution strategy.
- **No ads.** They would undermine trust and the premium positioning.

---

## 6. Current build audit

### 6.1 What exists

| Asset | Contents | Assessment |
|---|---|---|
| `flutter-app.zip` | `pubspec.yaml`, onboarding screen, exercise model, API service | Onboarding is a wireframe; no dashboard, player, persistence, or offline |
| `laravel-api.zip` | Exercise controller, ExerciseDB service, routes | Thin proxy to RapidAPI with naive filtering; stub progress logging; routes reference missing methods/controllers |
| `nextjs-app.zip` | Exercise API route, YouTube route, exercise DB types/plans, onboarding component | Demo API and static plans; no database, auth, UI shell, or generator |

### 6.2 Critical gaps

1. **No real program engine.** Goal and level are collected but not used meaningfully; the "12 routines" is hardcoded.
2. **No persistence.** No database, migrations, auth, user profiles, workout logs, or sync.
3. **No offline.** Flutter has no local database; Next.js has no service worker; media is remote.
4. **No curated exercise data.** RapidAPI and wger are runtime dependencies with inconsistent schemas, equipment names, and licensing.
5. **No media strategy.** YouTube IDs are hardcoded; YouTube API quota and embed availability are risks; no captions or transcripts.
6. **No accessibility work.** No semantics, labels, contrast tokens, focus states, captions, reduced motion, or screen-reader flows.
7. **No design system.** Inline styles, inconsistent colors, no tokens, no dark mode, no responsive rules.
8. **Three codebases.** Duplicated logic and no single source of truth for exercises or programs.
9. **Unsafe health claims risk.** "Move Sweat Thrive" is fine; but any implied medical or weight-loss guarantees need guardrails.
10. **Security and privacy gaps.** API keys are server-side in the scaffold, but there is no auth, rate limiting, data protection, export, or deletion.

### 6.3 Keep, fix, drop

| Item | Decision | Rationale |
|---|---|---|
| Onboarding concept (goal, level, location, equipment) | Keep and expand | Validated wedge; needs days/week, session length, limitations, and location-specific equipment |
| 60-second personalization promise | Keep | Strong activation hook; must be true |
| Location types (Gym/Home/Travel) | Keep and unify | Align naming with Full Gym/Minimal/Dumbbell/Zero; add Outdoor |
| Exercise model | Keep and extend | Add movement pattern, tags, equipment normalization, media, cues, safety notes |
| Substitution map | Keep and deepen | Core differentiator; needs graph logic and load/volume adjustments |
| Progress logging | Keep | Must become the habit loop, not a stub |
| ExerciseDB API proxy | Replace as core | Use as enrichment only; seed local curated DB |
| YouTube API | Demote | Supplemental only; licensing, quota, captions, and reliability risk |
| Static plans with hardcoded video IDs | Drop | Not personalized; not maintainable |
| Three separate clients | Cut | Unsustainable for one person |
| Next.js app | Keep only as marketing/SEO site | Programmatic SEO and share pages are valuable; not the v1 app |

### 6.4 Architecture decision required

The current stack duplicates product logic across Flutter, Next.js, and Laravel. Choose one of these:

**Option A (recommended if Flutter is comfortable): Flutter app + Laravel API + Postgres + Next.js marketing site.**
- Best for app-store presence, health integrations, offline, and native workout UX.
- Laravel only if you are productive in PHP; do not learn a framework while building the product.

**Option B (recommended if TypeScript is strongest or speed matters most): Next.js PWA + Supabase.**
- Fastest solo path, one language, excellent SEO, instant updates, no store review.
- Caveats: iOS PWA push/health integration limitations; app-store discovery lost; native-like workout experience is harder.

**Option C (recommended if PHP is not a strength and native matters): Flutter app + Supabase.**
- One client codebase, managed backend, less ops. Good balance for a solo founder.
- Supabase provides Postgres, auth, storage, edge functions, and row-level security.

**Do not run Flutter + Next.js as two full apps.** Next.js should be a static/SSR marketing site, exercise library, and share-page renderer. One client, one API.

---

## 7. Product definition

### 7.1 Product principles

1. **Value before account.** Let users experience a workout before sign-up.
2. **One tap to today.** The default screen answers "What do I do now?"
3. **Adapt, do not restart.** Location changes should not reset progress.
4. **Explain the swap.** Substitutions must state why and how to adjust.
5. **Offline is normal.** A workout should not fail because the gym Wi-Fi does.
6. **Accessible by default.** Contrast, targets, captions, semantics, and reduced motion are requirements.
7. **Honest coaching.** No guaranteed outcomes, no shame, no fake urgency.
8. **Small and correct.** Curated content beats volume.

### 7.2 Scope

| Priority | Features |
|---|---|
| **Must (MVP)** | 60-90 second onboarding; locations + equipment; rule-based 4-week program; Today screen; workout player; set logging; rest timer; substitution; offline current week; basic progress/PRs; account after first workout; notifications; safety screen; analytics; accessibility baseline; dark gym mode; responsive phone layouts |
| **Should (v1.1)** | Travel packs; hotel-gym templates; comeback/deload flow; deeper progress charts; custom exercises; Apple Health/Health Connect; share cards; referral; annual subscription |
| **Later (v2)** | Wearable recovery signals; AI form feedback; social feed/challenges; coach marketplace; nutrition; body composition; multi-language; tablet/desktop companion; B2B/hotel partnerships |
| **Never in v1** | Live classes; human coaching; calorie/macro tracking; medical advice; Facebook-style feed; ads; crypto/points economy; web + native + desktop simultaneously |

### 7.3 Onboarding specification

**Goal:** Time to first workout under 2 minutes; no wall of questions.

1. **Welcome:** One-sentence promise, "Start 60-second setup," and "I have an account." No account required.
2. **Goal:** Lose weight, build muscle, get stronger, improve mobility, endurance, general health. Single select; "Not sure" maps to general health.
3. **Experience:** Beginner, intermediate, advanced. Plain-language definitions.
4. **Schedule:** 2-6 days/week; session length 15/30/45 minutes.
5. **Where do you train?** Select one to start: Gym, Home, Travel, Outdoors. Support multiple later in settings.
6. **Equipment:** Pre-filled by location:
   - Gym: barbell, bench, dumbbells, cable, machines, pull-up bar, treadmill, rower, bike.
   - Home: bodyweight, dumbbells, bands, pull-up bar, kettlebell, mat, bench.
   - Travel: bodyweight, dumbbells, bands, hotel gym, treadmill.
   - Outdoors: bodyweight, pull-up bar, bands, bench, open space.
   - "Not sure" defaults to bodyweight and a hotel-gym template.
7. **Limitations (optional):** Knee, back, shoulder, wrist, pregnancy/postpartum, other. Use plain language and a disclaimer; do not diagnose.
8. **Preview:** Show the first workout summary and "Why this plan" (goal, schedule, equipment). Allow one-tap start or sign-up later.
9. **First workout:** Complete it, log one set, then offer account creation to save progress. Alternatively, allow "save on this device" and prompt account later.

**Acceptance criteria:**
- New user can start a workout without creating an account.
- Setup is completable in under 90 seconds on a 5.5-inch screen.
- Every question has a skip or default.
- Equipment selections are location-specific.
- The preview accurately reflects the generated first session.

### 7.4 Program engine (rule-based, MVP)

Do not use an LLM for v1 programming. Use deterministic rules that are safe, testable, and explainable.

**Inputs:** goal, experience, days/week, session length, location/equipment, limitations, optional age range, preferences.

**Exercise taxonomy:**
- Movement patterns: squat, hinge, horizontal push, horizontal pull, vertical push, vertical pull, lunge, carry, core anti-extension/anti-rotation, rotation, conditioning, mobility.
- Muscle groups: quads, hamstrings, glutes, calves, chest, back, shoulders, biceps, triceps, core, full body.
- Equipment: bodyweight, dumbbell, barbell, kettlebell, band, cable, machine, bench, pull-up bar, cardio machine, mat, other.
- Level: beginner, intermediate, advanced.
- Impact: low, moderate, high.
- Complexity: 1-5.
- Contraindication tags: knee, back, shoulder, wrist, pregnancy, balance.

**Program templates:**
- 2 days: full body A/B.
- 3 days: full body A/B/C or push/pull/legs.
- 4 days: upper/lower or push/pull/legs/upper.
- 5-6 days: upper/lower plus accessories or PPL variants.
- Session length: 15 minutes = 3 exercises, 30 = 4-5, 45 = 5-7, plus warm-up and cooldown.

**Prescription:**
- Beginner: 2-3 sets, 8-15 reps, RPE 5-7, focus on technique; 2-3 sessions/week.
- Intermediate: 3-4 sets, 6-12 reps, RPE 6-8; weekly volume progression.
- Advanced: 3-5 sets, 4-10 reps for strength/hypertrophy, RPE 6-9; undulating volume.
- Bodyweight: reps or seconds; progress via leverage, range, tempo, or added load.
- Cardio/conditioning: 10-30 minutes, zone 2 or intervals depending on goal.

**Progression:**
- Double progression: hit top of rep range on all sets, then increase load 2.5-5% (or add reps/time for bodyweight).
- Weekly volume increases capped at 5-10%.
- Deload every 4th week or when performance declines for 2 sessions.
- Missed sessions do not reset the program; shift the schedule.

**Safety:**
- Beginners start conservative.
- Respect limitation tags; substitute rather than remove.
- Warm-up and cooldown included.
- Clear "stop if pain" guidance.
- No medical claims.

**Explainability:** Show a short "Why this plan" and "Why this exercise" for trust.

### 7.5 Substitution engine (core differentiator)

**Triggers:**
- Equipment not available at current location.
- Equipment occupied (user taps "in use").
- User dislikes exercise.
- Pain or limitation.
- Travel mode with limited equipment.

**Ranking factors:**
1. Same movement pattern.
2. Same primary muscle group.
3. Similar difficulty/complexity.
4. Available equipment at this location.
5. User history and preference.
6. Safety/limitation compatibility.
7. Similar loading potential (barbell vs dumbbell vs machine vs bodyweight).

**Output:**
- Top 1-3 alternatives, each with:
  - Name and demo.
  - Why it is equivalent ("same horizontal push pattern; targets chest and triceps").
  - Load/volume adjustment ("use 2 dumbbells at 30-40% of your barbell bench load; add 1-2 reps").
  - One-tap swap.
- If no equivalent exists, suggest a reduced-scope session rather than a random exercise.

**Examples:**
- Barbell bench -> dumbbell bench -> push-up -> band chest press.
- Back squat -> goblet squat -> leg press -> split squat -> sit-to-stand.
- Cable row -> dumbbell row -> band row -> inverted row.
- Pull-up -> band-assisted pull-up -> lat pulldown -> dumbbell pullover.
- Deadlift -> Romanian deadlift with dumbbells -> hip hinge with band -> glute bridge.

**Acceptance criteria:**
- Substitution takes under 10 seconds.
- Every substitute has a reason and load guidance.
- Program history records the substitute so progression remains coherent.
- Substitution never selects an exercise that violates a limitation tag.

### 7.6 Workout player specification

- Exercise name, demo (looping video/GIF with captions/transcript), target muscles, equipment.
- Form cues (3-5 short cues), common mistakes, safety note.
- Set rows with previous performance, target reps/RPE, weight/reps/time inputs.
- Rest timer with presets, auto-start, pause, +15s, skip; audible/haptic/visual alerts; works with screen locked where possible.
- Swap, skip, add set, notes.
- Superset/circuit support.
- Session progress bar and estimated time remaining.
- Pause/resume; handle interruptions.
- Offline mode indicator and sync status.
- Finish summary: duration, volume, sets, PRs, next session.
- One-handed primary controls at the bottom; large touch targets.
- Keep screen awake during a session.

### 7.7 Progress specification

- **Automatic:** personal records (weight, reps, volume, estimated 1RM), weekly volume, sets per muscle group, consistency, streaks.
- **Simple charts:** strength trend per exercise, weekly workouts, volume by muscle group.
- **No mandatory body metrics.** Optional weight/measurements/photos later.
- **Comeback view:** "You have been away 12 days; here is a ramp-back week."
- **Export:** CSV/JSON; account deletion.
- **Share:** A clean workout card with no sensitive data by default.

### 7.8 Data model (minimum)

- `users` (id, auth provider, email, created_at, locale, timezone, unit preference)
- `profiles` (user_id, goal, experience, days_per_week, session_minutes, limitations, preferences)
- `locations` (id, user_id, name, type, equipment[], is_default)
- `exercises` (id, name, slug, pattern, primary_muscles[], secondary_muscles[], equipment[], level, impact, complexity, instructions, cues, mistakes, safety_notes, media, license, substitution_group)
- `exercise_equipment` (exercise_id, equipment_id, requirement: required/optional)
- `substitutions` (exercise_id, substitute_id, score, reason_template, load_adjustment)
- `programs` (id, user_id, goal, level, days_per_week, weeks, current_week, status)
- `program_days` (id, program_id, week, day, focus, session_minutes)
- `workout_exercises` (id, program_day_id, exercise_id, order, sets, rep_range, rpe, rest_seconds)
- `sessions` (id, user_id, program_day_id, location_id, started_at, completed_at, duration, notes)
- `set_logs` (id, session_id, exercise_id, set_number, weight, reps, seconds, rpe, is_warmup, completed)
- `personal_records` (user_id, exercise_id, type, value, achieved_at)
- `subscriptions` (user_id, plan, status, platform, renewal_date)
- `notifications` (user_id, type, scheduled_at, sent_at, status)
- `events` (analytics events; privacy-safe)

Use row-level security and server-side authorization. Never trust client-supplied user IDs.

### 7.9 Content requirements

For each of 150 exercises:
- Name, slug, aliases.
- Movement pattern and primary/secondary muscles.
- Equipment (normalized).
- Level, impact, complexity.
- 3-5 setup and execution cues.
- 2-3 common mistakes.
- Safety note and contraindication tags.
- 1 demo video or animation, 1 thumbnail, 1 transcript/caption file.
- At least 2 substitutions.
- License/source and attribution.
- "Why it works" one-liner.

**Coverage target:** 15-20 exercises per major movement pattern; enough to cover full gym, dumbbell-only, band-only, bodyweight, and hotel gym.

---

## 8. UX, UI, and accessibility

### 8.1 Information architecture

Bottom navigation (4 tabs):
1. **Today:** next workout, quick start, location switch, streak, comeback prompt.
2. **Train:** current program, week view, workout library, travel packs.
3. **Progress:** PRs, volume, consistency, history, exercise trends.
4. **You:** profile, locations and equipment, preferences, accessibility, subscription, privacy, help.

Session screen is a focused modal flow outside the tab bar. Rest timer persists as a compact bar. Deep links: today, workout, exercise, program, share card.

### 8.2 Core user flows

**First run:**
Install -> welcome -> goal -> experience -> schedule -> location -> equipment -> limitations (optional) -> first workout preview -> start -> finish -> save progress (account prompt) -> Today.

**Daily:**
Open -> Today shows "Upper Body A, 32 min, Gym" -> Start -> warm-up -> exercise 1 -> log set -> rest timer -> ... -> finish -> summary -> share/streak -> next session date.

**Location switch:**
Today -> location selector -> choose "Hotel" -> preview adapts ("3 exercises swapped, same push/pull/legs focus") -> start. If offline, use downloaded pack.

**Substitution:**
During exercise -> "Equipment in use" or "Swap" -> bottom sheet with 3 alternatives and reasons -> choose -> load guidance -> log as normal. History records both the prescribed and actual exercise.

**Missed workout:**
Open -> "You missed Tuesday. Move it to Thursday or skip this week?" -> choose -> program shifts without guilt.

**Lapse return:**
Open after 14 days -> "Welcome back. Start with a 20-minute ramp-back session?" -> conservative volume -> streak repair (do not fake it).

**Offline:**
No connection -> banner "Offline: this week's workouts are available" -> complete and log -> sync when online -> conflict resolution favors the latest completed set, with a sync log.

**Paywall:**
After 2-3 completed workouts -> show value recap ("You completed 3 workouts, 2 PRs, 1 location swap") -> annual default, monthly option, restore purchases, clear cancellation, no fake urgency.

### 8.3 Screen list for MVP

- Splash / auth gate (optional)
- Welcome
- Onboarding steps (goal, experience, schedule, location, equipment, limitations, preview)
- Today
- Location switcher
- Program week view
- Workout preview
- Active workout
- Exercise detail / demo
- Substitution sheet
- Rest timer
- Workout summary
- Progress dashboard
- Exercise progress detail
- History
- Profile
- Locations and equipment
- Preferences / accessibility
- Notifications
- Subscription / paywall
- Privacy, terms, disclaimer
- Help / feedback
- Empty, error, offline, loading states

### 8.4 Brand and visual direction

**Concept:** "Athletic editorial." Bold, useful, human. The energy of a gym poster with the clarity of a well-designed training log.

- **Palette:**
  - Ink `#0B0B0C` (primary text/dark background)
  - Paper `#FAF7F2` (light background)
  - Signal Orange `#FF4D00` (brand accent; use with ink text, not white small text)
  - Deep Orange `#B33600` (accessible orange text on light backgrounds)
  - Slate `#5C5C63` (secondary text)
  - Success `#1B7F4B`, Warning `#9A6700`, Danger `#B42318`, Info `#1D4ED8`
- **Contrast notes:**
  - `#FF4D00` on white is about 3.3:1: acceptable for large text and UI components, not normal text.
  - Ink on Signal Orange is about 6.3:1: use for CTA labels.
  - White on Signal Orange is about 3.3:1: avoid for small text.
  - `#B33600` on white is about 6.1:1: use for links and small accent text on light backgrounds.
  - Signal Orange on Ink is about 6.0:1: good for dark-mode accents.
- **Typography:**
  - Display: a strong grotesque such as Archivo Black, Bricolage Grotesque, or Space Grotesk (check license).
  - Body/UI: Inter or Atkinson Hyperlegible (accessibility-friendly).
  - Numerals: tabular for weights, reps, timers.
  - Minimum body size 16px; support 200% text scaling without loss of function.
- **Layout:**
  - 4/8px spacing grid; 16px screen margins; 12-column web grid.
  - 48px minimum touch targets (iOS 44pt, Android 48dp).
  - Cards with 16px radius; flat surfaces; strong hierarchy; no glassmorphism.
  - Primary action at the bottom, within thumb reach.
  - Persistent rest timer; safe-area aware.
- **Imagery:** Real, diverse people; correct exercise demonstrations; no stock gym clichés; alt text and captions.
- **Motion:** 150-250ms ease-out; purposeful; respect reduced motion; no autoplay video with sound.
- **Modes:** System, Light, Dark ("Gym mode": high contrast, larger timer, dim-friendly).
- **Voice:** Direct, encouraging, specific. "Bench is busy? Try dumbbell press at 30-40% of your usual load." Not "Crush it, bro."

### 8.5 Accessibility requirements (WCAG 2.2 AA)

**Perceivable**
- 1.4.3 Contrast (minimum) 4.5:1 for body text; 3:1 for large text and UI components.
- 1.4.4 Resize text to 200% without loss of content/function.
- 1.4.10 Reflow at 320 CSS px width.
- 1.4.11 Non-text contrast 3:1 for controls, focus, and meaningful graphics.
- 1.4.12 Text spacing adjustments do not break layout.
- 1.2.2 Captions for prerecorded video.
- 1.2.3 Audio description or text alternative for video content.
- 1.1.1 Non-text content has alt text.
- Do not use color alone to convey meaning (equipment, warnings, progress).

**Operable**
- 2.1.1 Keyboard operable on web; external keyboard support on tablet.
- 2.1.4 No keyboard traps.
- 2.4.3 Focus order is logical.
- 2.4.7 Focus visible.
- 2.4.11 Focus not obscured by sticky elements.
- 2.5.7 Dragging movements have a single-pointer alternative.
- 2.5.8 Target size minimum 24x24 CSS px; design for 44-48.
- 2.2.1 Timing adjustable; rest timers extendable.
- 2.3.1 No flashing; 2.3.3 animation from interactions can be disabled.
- 2.4.1 Bypass blocks on web.
- 2.4.5 Multiple ways to locate content (nav, search, links).

**Understandable**
- 3.1.1 Language of page; 3.1.2 language of parts.
- 3.2.3 Consistent navigation; 3.2.4 consistent identification.
- 3.2.6 Consistent help.
- 3.3.1 Error identification; 3.3.3 error suggestion; 3.3.4 error prevention for legal/financial data.
- 3.3.7 Redundant entry avoided.
- 3.3.8 Accessible authentication: support password managers, passkeys, magic links; no cognitive puzzles.
- Labels and instructions visible; no placeholder-only labels.

**Robust**
- 4.1.2 Name, role, value for custom controls.
- 4.1.3 Status messages announced without focus change.
- Semantic headings; logical landmarks on web.
- Test with VoiceOver (iOS), TalkBack (Android), NVDA/JAWS (web).

**Mobile-specific**
- Screen-reader labels for all controls; group set rows meaningfully.
- Announce exercise name, set number, target, and previous result; do not spam live regions during the rest timer.
- Haptic + visual + audio feedback; never haptic-only.
- Support dynamic type and bold text.
- Reduce motion setting respected.
- Large tap areas; no drag-only reordering.
- Landscape support for video; orientation lock only if it does not break function.
- Captions and transcripts available offline.
- Accessible authentication and account deletion.

**Inclusive content**
- Variations for knee, back, shoulder, wrist, pregnancy/postpartum, balance, and low mobility.
- Weight-neutral language option; no shaming.
- Diverse body sizes, ages, genders, and abilities in imagery.
- Older-adult program with low-impact progressions.

### 8.6 Navigation, orientation, and platform behavior

- **Phone portrait:** primary experience; bottom tabs; session controls at the bottom; rest timer docked.
- **Phone landscape:** video fullscreen; timer and set log remain usable; no loss of function.
- **Tablet:** two-pane layout (Today + workout details; progress list + chart).
- **Web (marketing + share pages):** responsive, keyboard accessible, SEO-optimized; no core workout flow in v1 unless PWA is chosen.
- **Android back:** predictable; session exit confirmation; unsaved set warning.
- **iOS swipe-back:** supported where appropriate; avoid conflict with horizontal charts.
- **Deep links:** `oomphit://today`, `oomphit://workout/{id}`, `oomphit://exercise/{slug}`, web share URLs.
- **Offline:** explicit banner; queued logs; last-write-wins with a visible sync log.
- **Notifications:** opt-in, contextual, quiet hours, no streak shaming.

### 8.7 Microcopy examples

- Empty Today: "No program yet. Build one in 60 seconds."
- Location switch: "Hotel gym? We swapped 3 exercises and kept your push/pull/legs focus."
- Substitution: "Bench busy. Dumbbell press trains the same pattern. Use 30-40% of your barbell load and add 1-2 reps."
- Missed workout: "Life happens. Move it to Thursday, or skip and continue."
- Comeback: "Welcome back. A 20-minute ramp-back session is ready."
- Paywall: "You have completed 3 workouts and set 2 PRs. Keep the program going for less than a coffee a month."
- Error: "We could not save that set. It is stored on this device and will sync when you are back online."
- Safety: "Stop if you feel sharp pain, dizziness, or chest discomfort. This app is not medical advice."

### 8.8 State requirements

- Loading: skeleton screens, not spinners for primary content.
- Empty: explanatory, with one action.
- Error: plain language, retry, and offline fallback.
- Offline: visible but not alarming; show what works.
- Success: understated confirmation; no confetti for every set.
- Sync conflict: explain which version won and why.
- Subscription: restore purchases, manage subscription link, clear renewal date.

---

## 9. Technical strategy and sustainability

### 9.1 Platform decision

| Option | Pros | Cons | Verdict |
|---|---|---|---|
| Flutter mobile + API | Native app-store presence; strong offline; health integrations; one client codebase for Android/iOS | Two platform builds; app review; more setup | **Recommended if mobile is the priority** |
| Next.js PWA + Supabase | Fastest iteration; one language; SEO; instant updates; no store fees | iOS PWA limitations; less native; app-store discovery lost | **Recommended if speed/web-first is the priority** |
| Three separate clients | Maximum coverage | Unsustainable for a solo founder; duplicated logic; three bug surfaces | **Reject** |

Given the product is a gym/travel companion, mobile is the natural home. Build **Flutter Android first**, then iOS once retention and reviews are healthy. Keep a **Next.js marketing site** for SEO and share pages.

### 9.2 Stack recommendation

**If mobile-first:**
- Flutter (Dart), Material 3 with custom theme, `go_router`, Riverpod or Bloc, Drift/SQLite for offline, Dio/http, secure storage, RevenueCat for subscriptions, Sentry, PostHog or a privacy-friendly analytics tool.
- Backend: Laravel if you are already productive; otherwise Supabase (Postgres, auth, storage, RLS, edge functions). Avoid running both.
- Media: Cloudflare R2/S3 + image/video CDN; compressed loops; WebVTT captions.
- CI/CD: GitHub Actions + Codemagic or Fastlane; internal testing tracks.

**If PWA-first:**
- Next.js (App Router), TypeScript, Tailwind, shadcn/ui or custom components, Supabase, Workbox/service worker, IndexedDB (Dexie), Stripe + RevenueCat Web Billing or native wrappers later.
- Hosting: Vercel/Cloudflare; Postgres via Supabase/Neon.
- Media: same as above.

### 9.3 Architecture

```
Flutter app (offline SQLite)  <-->  API (Laravel or Supabase)  <-->  Postgres
        |                                   |
        |-- media cache/CDN <---------------+--> object storage + CDN
        |-- analytics/crash (PostHog/Sentry)
        |-- subscriptions (RevenueCat/StoreKit/Play Billing)
        |-- health (HealthKit/Health Connect) [v1.1]
Next.js marketing site (SSG/SEO) --> programmatic exercise/workout pages + share pages
```

**Sync strategy:** local-first writes, queued mutations, idempotency keys, server timestamps, conflict log. Download the current week and media on Wi-Fi; allow "download next week."

**APIs:** versioned, rate-limited, authenticated; no direct third-party API keys in the client; cache exercise data locally; fallback to bundled content.

### 9.4 Content and licensing

- **Do not scrape** competitor apps or exercise sites.
- Evaluate open datasets (for example wger and free-exercise-db) for license compatibility and attribution; verify media licenses separately from data licenses.
- Prefer building a small, internally curated library with licensed or self-produced media. 150 correct exercises is enough for launch.
- YouTube embeds are supplemental only: API quotas, ads, unavailable videos, lack of captions, and licensing make them unsafe as the core.
- Keep a license register: source, license, attribution, expiration, territory.
- Budget for media: start with animations/GIFs or licensed loops; self-film key exercises later.

### 9.5 Security, privacy, and compliance

- Health and fitness data is sensitive. Minimize collection; do not collect what you do not use.
- Encrypt in transit (TLS) and at rest; use row-level security; least-privilege API keys.
- Support account deletion and data export (required by Apple and good practice).
- Privacy policy, terms, health disclaimer, cookie/consent where required.
- GDPR for EU/UK users; Nigeria Data Protection Act 2023 (NDPA) if targeting Nigeria; other local laws as applicable.
- No third-party advertising trackers on health data. Analytics should be privacy-friendly and disclosed.
- Age gate: 16+ or 18+ depending on market; parental consent where required.
- Medical disclaimer: not medical advice; consult a professional; stop if pain/dizziness/chest discomfort.
- Injury screening: short PAR-Q-style readiness questions; encourage medical clearance for at-risk users.
- Payment security: use Stripe/Paystack/RevenueCat; never store card data.
- App store compliance: account deletion, subscription disclosure, privacy nutrition labels, data safety form, minimum functionality, health claims.

### 9.6 Observability and cost

- Crash reporting: Sentry or Firebase Crashlytics.
- Product analytics: PostHog (EU/self-host option), Amplitude, or a lightweight event pipeline.
- Uptime/API monitoring: Better Stack/UptimeRobot; database backups.
- Feature flags/remote config for safe rollout.
- Initial monthly cost target: USD 0-100 (domain, app store fees amortized, Supabase/Vercel free tiers, media CDN, analytics, email). Keep RapidAPI/YouTube costs variable and capped.
- Budget guardrails: per-user media cost, API quotas, storage lifecycle rules.

### 9.7 Solo-founder operating model

- **Scope:** one client, one API, one content pipeline.
- **Cadence:** weekly release train; monthly content drop; quarterly accessibility and security audit.
- **Support:** in-app FAQ, feedback form, async email; no live chat in v1.
- **Documentation:** architecture decision records, content style guide, runbook, incident checklist.
- **Bus factor:** managed services, backups, secrets manager, documented deploy steps.
- **Automation:** CI tests, lint, type checks, schema validation for exercise content, broken-link checks, screenshot tests.
- **Workload:** assume 20-30 focused hours/week. A realistic MVP is 10-14 weeks, not 4.
- **Kill criteria:** if after 8 weeks of beta there is no evidence of weekly retention or substitution usage, narrow the wedge or stop.

### 9.8 90-day roadmap

**Weeks 1-2: Decide and validate**
- Choose client/backend/market; run 10 interviews; launch a fake-door landing page; collect waitlist/pre-sales; finalize brand and design tokens.
- Define exercise taxonomy and seed 40 exercises.

**Weeks 3-4: Foundations**
- Data model, auth, exercise content pipeline, design system, navigation shell, analytics events, CI.
- Build onboarding and Today.

**Weeks 5-7: Core loop**
- Program generator, workout player, set logging, rest timer, substitution engine, basic progress, offline current week.
- Seed 150 exercises and 8 equipment profiles.

**Weeks 8-9: Trust and polish**
- Account/sync, notifications, safety screens, accessibility pass, dark mode, error/offline states.
- Internal dogfooding; fix crashes and performance on low-end Android.

**Week 10: Beta**
- 50 external beta users; instrument activation, completion, substitution, retention intent; 5 usability tests.
- Fix top 10 issues.

**Weeks 11-12: Monetization and launch prep**
- Paywall, RevenueCat, restore purchases, terms/privacy, store listings, screenshots, ASO, share cards.
- Accessibility audit and screen-reader testing.

**Week 13: Launch**
- Android launch; iOS TestFlight; Product Hunt/communities; founder-led content; monitor daily.
- Post-launch: weekly iteration, monthly content, retention experiments.

---

## 10. Go-to-market

### 10.1 Launch wedge

Lead with the moment, not the feature:

- "Your hotel gym has three machines. Here is your workout."
- "The bench is taken. Here is what to do instead."
- "One program. Gym, home, travel. No restarting."

### 10.2 Programmatic SEO (highest-leverage solo channel)

Build a Next.js marketing site with:
- Exercise library pages (150-300) with correct demos, cues, mistakes, and substitutions.
- Workout pages: "15-minute hotel gym workout," "dumbbell-only full body," "no-equipment beginner workout," "apartment workout no jumping," "gym machine alternatives," "travel workout plan."
- Comparison pages: "Oomph-it vs Fitbod," "Oomph-it vs Hevy," "best workout app for travel."
- Location pages: "hotel gym workout," "small apartment workout," "outdoor park workout."
- Glossary and guides: RPE, progressive overload, deload, substitution.

Each page should be genuinely useful, accessible, and internally linked. This compounds while you sleep and builds the content moat.

### 10.3 Short-form content

- 15-30 second videos: "Machine taken? Do this instead," "Hotel gym workout with 3 machines," "How to keep progressing while traveling."
- Founder-led build-in-public: decisions, user interviews, lessons.
- Micro-creators in fitness, travel, digital nomad, and beginner niches; affiliate/revenue share.
- Post to TikTok, Reels, Shorts, and LinkedIn (for corporate wellness).

### 10.4 Communities

- Reddit: r/fitness, r/homegym, r/xxfitness, r/travel, r/digitalnomad, r/bodyweightfitness. Provide value first; do not spam.
- Facebook groups for travelers, remote workers, beginners, and older adults.
- Discord/WhatsApp beta community; weekly feedback.
- Local gyms and personal trainers as referral partners.

### 10.5 Partnerships

- Boutique hotels and serviced apartments: QR codes in gyms, custom hotel-gym templates.
- Corporate wellness and travel programs: B2B licenses later.
- Personal trainers: white-label program delivery or referral.
- Equipment brands: affiliate or co-marketing later.

### 10.6 App store optimization

- Title: "Oomph-it! Workout Anywhere"
- Subtitle: "Gym, Home & Travel Plans"
- Keywords: workout planner, gym workout, home workout, travel workout, dumbbell workout, beginner strength, workout log, equipment.
- Screenshots: show the location switch, substitution, workout player, progress. Use plain-language captions.
- Preview video: 30 seconds, captioned, no sound dependency.
- Ratings prompt after a successful workout, not at launch.

### 10.7 Referral and launch sequence

- Waitlist with a shareable "founding member" offer.
- Pre-sell lifetime at a capped early-bird price to validate willingness to pay.
- Referral: give a week, get a week (cap abuse).
- Launch sequence: beta testimonials -> waitlist early access -> public launch -> challenge ("7 days, 3 locations") -> content series -> partnership announcements.

---

## 11. Measurement

### 11.1 North star

**Weekly completed workouts by active users** (or completed workouts per weekly active user). It captures both habit and value.

### 11.2 KPI tree

| Stage | Metric | Target | Notes |
|---|---|---|---|
| Acquisition | Install-to-onboarding-start | 70%+ | Store listing and first screen |
| Activation | First workout within 24h | 40%+ | Time to first workout < 2 min |
| Activation | Onboarding completion | 75%+ | Every step skippable |
| Engagement | Workouts per weekly active user | 2.5+ | Core habit |
| Engagement | Substitution use per active user | 0.5+ | Validates wedge |
| Engagement | Location switches per active user | 0.2+ | Validates continuity |
| Retention | D1 / D7 / D30 | 35% / 20% / 8-12% | Category D30 is 3.5-8% |
| Monetization | Download-to-paid (freemium) | 3-5% | RevenueCat freemium median ~2.1% |
| Monetization | Trial-to-paid | 35-45% | Health/fitness median ~40% |
| Monetization | Annual share of new subs | 60%+ | Better retention |
| Monetization | Monthly churn | <6% | Watch first-month cancellation |
| Quality | Crash-free sessions | 99.5%+ | Sentry/Firebase |
| Quality | p95 API latency | <300ms | Cache and bundle |
| Quality | WCAG 2.2 AA core flows | Pass | Manual + automated audit |
| Love | App rating / NPS | 4.5+ / 40+ | Prompt after success |

### 11.3 Event taxonomy (minimum)

- `onboarding_started`, `onboarding_step_completed`, `onboarding_completed`
- `program_generated`, `workout_previewed`, `workout_started`
- `set_logged`, `exercise_skipped`, `exercise_swapped` (reason, from, to)
- `rest_timer_used`, `workout_completed`, `workout_abandoned`
- `location_switched`, `offline_workout_started`, `sync_completed`, `sync_failed`
- `pr_achieved`, `streak_extended`, `comeback_started`
- `paywall_viewed`, `trial_started`, `subscription_started`, `subscription_cancelled`
- `share_card_created`, `referral_sent`
- `error_shown` (type, screen), `screen_viewed`

Do not log health details beyond what is necessary; hash or aggregate where possible.

---

## 12. Validation plan: two weeks, under USD 100

The goal is not a perfect study; it is to replace assumptions with cheap evidence before writing expensive code.

### Week 1

1. **Mine 300 reviews** from Fitbod, Freeletics, Hevy, Nike Training Club, and two travel/bodyweight apps. Tag complaints: connectivity, pricing, equipment, travel, beginner, progress, bugs. Output: top 10 pain quotes.
2. **Interview 10 people** (3 travelers, 3 home users, 2 gym beginners, 1 returning lifter, 1 older adult). 20 minutes each, remote. Ask about the last time their workout was disrupted by location/equipment, what they did, and what they would pay for.
3. **Fake-door landing page** with two headlines:
   - A: "One program. Every location."
   - B: "Never skip a workout because your equipment changed."
   Measure waitlist conversion and which headline wins.

### Week 2

4. **Concierge MVP:** deliver 2 weeks of adaptive workouts via WhatsApp/Notion to 5 users. Observe whether they complete sessions and ask for substitutions.
5. **Prototype test:** 5-8 users click through a Figma prototype of onboarding, Today, substitution, and offline state. Measure task success and confusion.
6. **Pre-sell:** offer a capped founding lifetime membership. Target 20-25 pre-sales or 300 waitlist signups. If neither, narrow the wedge or change the audience.
7. **ASO/keyword check:** validate search demand for "travel workout," "hotel gym workout," "dumbbell only," "machine alternatives."

### Go/no-go criteria

- At least 6 of 10 interviewees describe the location/equipment disruption as a real recurring problem.
- At least 3 of 5 concierge users complete 4+ workouts in two weeks.
- Landing page conversion at least 15% from targeted traffic, or 20+ pre-sales.
- Users understand the substitution concept without explanation.
- You can name the first 100 users and where to find them.

If these fail, do not build the full app. Test a narrower offer or a different audience.

---

## 13. Risks and mitigations

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Retention stays at category lows | High | High | Nail activation, one-tap Today, progress proof, reminders, travel use case, comeback flow |
| Content licensing/cost | Medium | High | Curated 150 exercises; verify licenses; self-produce key media; budget |
| Injury/liability | Medium | High | Safety screening, conservative programming, clear disclaimers, no medical claims, insurance review |
| Privacy breach/regulatory | Low-medium | High | Data minimization, encryption, RLS, deletion/export, privacy policy, regional compliance |
| Third-party API changes/costs | Medium | Medium | Local seeded DB; APIs only for enrichment; graceful fallbacks |
| Scope creep | High | High | One client, one API, strict MVP list, weekly review |
| Solo burnout | High | High | 10-14 week realistic plan, automation, async support, scope cuts |
| Platform rejection | Low-medium | Medium | Follow store guidelines, account deletion, subscription disclosure, minimum functionality |
| Pricing rejection | Medium | Medium | Free core, fair annual price, regional pricing, easy cancel, no dark patterns |
| Competitor copies wedge | Medium | Medium | Execution, brand, content moat, user history, speed |
| AI hype distracts | High | Medium | Use deterministic rules first; add AI only where it measurably improves outcomes |
| Accessibility debt | Medium | Medium | Build tokens and semantics from day one; audit before launch |

---

## 14. Decisions needed before building

1. **Launch market:** Nigeria/Africa, global/US-UK, India/SEA, or another region? This affects pricing, payments (Paystack/Flutterwave vs Stripe), device targets, languages, and privacy law.
2. **Primary client:** Flutter mobile (recommended), Next.js PWA, or both? Pick one for v1.
3. **Backend:** Laravel (if already productive), Supabase/Firebase (recommended for solo speed), or no preference.
4. **Monetization:** freemium subscription (recommended), free plus affiliate, one-time/lifetime, or undecided.
5. **Content approach:** open datasets only, small licensed library, or self-filmed. Budget and timeline?
6. **Brand:** keep "Oomph-it!" and "Move. Sweat. Thrive."? Check trademark/domain before investing.

---

## Appendix A: Source list

- ACSM, "The Future of Fitness: ACSM Announces Top Trends for 2026": https://www.acsm.org/top-fitness-trends-2026/
- ACSM, 2025 trends: https://www.acsm.org/top-fitness-trends-2025/
- FitPro summary of 2025 ACSM trends: https://www.fitpro.com/blog/2025-acsm-worldwide-fitness-trends/
- Kinesiology Kris summary of 2026 ACSM trends (secondary; includes mobile app usage figures): https://www.kinesiologykris.com/articles/acsm-fitness-trends-2026
- Quartz summary of 2026 ACSM trends: https://qz.com/acsm-fitness-trends-2026
- Business of Apps health and fitness app benchmarks: https://www.businessofapps.com/data/health-fitness-app-benchmarks/
- Wellness Zenith summary of 2025 benchmarks: https://wellnesszenith.uk/health-fitness-app-benchmarks-2025.html
- AppsFlyer benchmarks: https://www.appsflyer.com/benchmarks/
- Adjust Mobile App Trends 2025: https://www.adjust.com/resources/ebooks/mobile-app-trends-2025
- RevenueCat State of Subscription Apps 2025: https://www.revenuecat.com/state-of-subscription-apps-2025
- RocketShip HQ summary of RevenueCat 2025/2026 benchmarks: https://www.rocketshiphq.com/revenuecat-state-of-subscription-apps-2025-summary/
- AppReviewLens market gaps analysis: https://appreviewlens.dev/blog/market-gaps-fitness-apps
- Hevy vs Fitbod comparison: https://www.hevyapp.com/compare/fitbod/
- Fitbod pricing/help: https://help.fitbod.me/hc/en-us/sections/1500000506081-Subscriptions
- Freeletics pricing guide: https://liftyours.com/pricing/freeletics/
- Nike Training Club pricing guide: https://liftyours.com/pricing/nike-training-club/
- Muscle and Brawn gym intimidation statistics: https://muscleandbrawn.com/statistics/gym-intimidation/
- PRStreak gym anxiety statistics: https://prstreak.com/blog/gym-intimidation-statistics
- Frontiers study on social gym intimidation: https://www.frontiersin.org/journals/sports-and-active-living/articles/10.3389/fspor.2026.1712367/full
- Luxury Travel Magazine on fitness apps for travelers: https://www.luxurytravelmagazine.com/news-articles/best-fitness-apps-for-luxury-travelers-who-refuse-to-skip-a-workout
- Tatler Asia on travel fitness apps: https://www.tatlerasia.com/lifestyle/travel/apps-travel-fitness-routine
- HotelGyms on Fitbod gym profiles for travel: https://www.hotelgyms.com/blog/fitbod-gym-profiles-travel-guide
- WCAG 2.2: https://www.w3.org/TR/WCAG22/
- Apple Human Interface Guidelines: https://developer.apple.com/design/human-interface-guidelines
- Material Design 3: https://m3.material.io/
- WHO disability fact sheet: https://www.who.int/news-room/fact-sheets/detail/disability-and-health
- Nigeria Data Protection Act 2023 overview (NDPC): https://ndpc.gov.ng/
- GDPR (EU): https://gdpr.eu/

---

## Appendix B: First 150-exercise library plan

**Movement pattern coverage**

| Pattern | Target count | Examples |
|---|---|---|
| Squat | 18 | Back squat, front squat, goblet squat, split squat, Bulgarian split squat, leg press, step-up, sit-to-stand, wall sit |
| Hinge | 18 | Deadlift, Romanian deadlift, sumo deadlift, hip thrust, glute bridge, good morning, kettlebell swing, back extension |
| Horizontal push | 16 | Bench press, incline press, dumbbell press, push-up, band press, cable press, floor press, machine press |
| Horizontal pull | 16 | Barbell row, dumbbell row, cable row, seated row, inverted row, band row, face pull, rear delt fly |
| Vertical push | 14 | Overhead press, dumbbell shoulder press, landmine press, pike push-up, band press, machine press |
| Vertical pull | 14 | Pull-up, chin-up, assisted pull-up, lat pulldown, band pulldown, dumbbell pullover |
| Lunge | 12 | Forward lunge, reverse lunge, walking lunge, lateral lunge, curtsy lunge, step-down |
| Carry | 8 | Farmer carry, suitcase carry, front rack carry, overhead carry |
| Core | 18 | Plank, side plank, dead bug, bird dog, hollow hold, cable crunch, Pallof press, leg raise |
| Rotation | 8 | Med ball throw, cable rotation, band rotation, Russian twist |
| Conditioning | 8 | Walk, incline walk, bike, rower, intervals, stair climb, shadow boxing, jump rope |
| Mobility | 10 | Hip flexor stretch, ankle mobility, thoracic rotation, shoulder dislocate, cat-cow, 90/90 |

**Equipment profiles**

1. Full gym (barbell, rack, bench, dumbbells, cables, machines, cardio).
2. Dumbbell-only (dumbbells, bench optional).
3. Home minimal (dumbbells, bands, mat, pull-up bar optional).
4. Bodyweight only (no equipment, small space).
5. Hotel gym (dumbbells, treadmill, bike, bench, cable machine, no barbell).
6. Bands only (resistance bands, door anchor).
7. Kettlebell-only (one or two kettlebells).
8. Outdoor (bodyweight, pull-up bar, bench, open space).

**Content QA checklist**

- Name and aliases match common search terms.
- Equipment normalized and tested against profiles.
- Primary/secondary muscles correct.
- Cues are actionable and safe.
- Contraindications tagged.
- At least two substitutions.
- Media shows the full range of motion; captions/transcript present.
- License recorded.
- Reviewed by a qualified trainer before launch.

---

## Appendix C: Build backlog (first sprint)

**P0**
- Choose stack and scaffold repository structure.
- Design tokens and core components (buttons, inputs, cards, chips, timer, set row, bottom sheet).
- Database schema and migrations.
- Exercise content schema and 40 seed exercises.
- Onboarding flow with validation and preview.
- Today screen with generated first workout.
- Program generator v1 (full body 3-day, beginner).
- Workout player with set logging and rest timer.
- Local persistence and offline current week.
- Analytics event wrapper and crash reporting.
- CI: lint, type check, tests, build.

**P1**
- Location profiles and equipment editor.
- Substitution engine v1 and UI.
- Progress dashboard and PR detection.
- Auth and sync.
- Notifications and reminders.
- Dark mode and accessibility baseline.
- Safety/onboarding disclaimer.
- 150-exercise content review.

**P2**
- Paywall and subscription.
- Travel packs.
- Share cards.
- Referral.
- ASO assets.
- Beta feedback loop.

---

## Appendix D: Interview script (20 minutes)

1. Tell me about the last time you worked out somewhere other than your usual gym. What happened?
2. What did you do when the equipment you expected was not available or was busy?
3. How did you decide what to do instead? How confident were you?
4. What happened to your program or progress after the disruption?
5. What apps, videos, or notes did you use? What worked and what did not?
6. How much time do you usually have for a workout when you travel?
7. What would make you trust an app's exercise substitution?
8. If an app kept one program across gym, home, and travel, what would you expect it to do?
9. What would make you pay for that? What price feels fair?
10. What would make you stop using it?

**Probe for behavior, not opinions.** Ask for the last specific instance. Record exact quotes. Do not pitch the product until the end.

---

## Final recommendation

Build the smallest product that proves continuity:

- One curated program.
- Three locations: Gym, Home, Travel.
- One excellent substitution flow.
- Offline workouts.
- Clear progress.
- Fair pricing.
- Accessible by default.

That is a product people can describe in one sentence, remember, and recommend. The broader platform can wait.
