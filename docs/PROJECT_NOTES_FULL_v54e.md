# Restaurant Simulator 3D — Phase 6 (ပထမ + ဒုတိယ + တတိယပိုင်း): Interior Assets + Interior Lighting + Exterior City

Godot Engine 4 အတွက် စားသောက်ဆိုင် 3D Simulator project ဖြစ်ပါတယ်။
**Phase 1 (Greybox)** — ဆိုင်အတွင်းပိုင်း (8m × 6m) ကို **CSGBox3D** တုံးများဖြင့် တည်ဆောက်ထားပြီး
**Phase 2** — **RayCast3D + Crosshair** ဖြင့် ပန်းကန်၊ ခွက်၊ ဟင်းခွက်၊ သတင်းထားများကို
**ကောက်ယူ (Pick) / ချ (Drop)** လုပ်နိုင်ပြီး **ဖုန်း/တက်ဘလက် (touchscreen)** မှာလည်း
**Virtual Joystick + Touch Look + TouchScreenButton** များဖြင့် ကစားနိုင်ပါပြီ။
**Phase 3** — **မီးဖိုပေါ်ရှိ ဒယ်အိုး** ထဲ **အသားစိမ်း (Raw Meat)** ကို ထည့်လိုက်လျှင်
**Timer & State Machine** ဖြင့် ချက်ပြုတ်ကာ အချိန်ကြာလျှင် **အသားကျက် 3D မော်ဒယ်လ်**
အဖြစ် ပြောင်းလဲသွားပါမယ် (ဒယ်အိုးပေါ် ကြာကြာထားလျှင် မီးပွားသွားသည်!)
**Phase 4** — **ဖောက်သည် NPC များ** တံခါးမှ ဝင်လာပြီး နံရံ/စားပွဲများကို ရှောင်၍
**ကောင်တာရှေ့မှာ အော်ဒါမှာတာ** (`NavigationRegion3D` + `NavigationAgent3D` လမ်းကြောင်း) —
မင်းက ချက်ပြီးအသားကို လက်ဆောင်လျှင် **စားပွဲဘေးသွား စားပြီး ဆိုင်မှ ထွက်သွားပါမယ်**။
**Phase 5** — ဖောက်သည် စားပြီးတိုင်း **ငွေ (ks) ဝင်လာတာ** ညာအပေါ် HUD မှာ မြင်ရပြီး
**Upgrade ခလုတ် ၃ ခု** နဲ့ **စားပွဲအသစ် ဝယ် / မီးဖိုအမြန် ဝယ် / ပရိသတ် ဖိတ်ခေါ်** လို့ရပါပြီ။
**Phase 6 (ပထမပိုင်း)** — Greybox တုံးများကို **အချောထည် 3D Model များ** နဲ့ အစားထိုးပြီ —
**ပန်းကန် (အဝိုင်း + ထမင်းလုံး) / ခွက် (လက်ကိုင် + ကော်ဖီ) / ဟင်းခွက် (ဟင်းရည်) / အသား (အဆီမျဉ်း)**
ကနေ **မီးဖို (သံပြား + knobs + ဒယ်အိုး rim/handles) / POS စက် (မျက်နှာပြင် + keypad) / ပုလင်းများ / tablecloth / cushion** အထိ —
ဖောက်သည်ကလည်း **ခြေထောက်/လက်/ဆံသား/မျက်စိ** ပါလာပြီး **ခုံပေါ် အမှန်တကယ် ထိုင်သည်**
(sit tween + ခြေဖြူး + စားပွဲဆီ မျက်နှာမူ) + **shirt အရောင် ကျပန်း**!
**Phase 6 (ဒုတိယပိုင်း)** — **မျက်နှာကြက် (Ceiling) ပိတ်ပြီး** ဆိုင်အတွင်းပိုင်းကို
**မီးဆိုင်း (hanging lamp) ၄ လုံး** ချိတ်ကာ **OmniLight3D နွေးရောင်** အလင်း ထည့်ပြီး —
ဖုန်းမှာ **PC ခလုတ် hint (WASD...) အလိုအလျောက် ဖျောက်** + hint စာသားများ
**"Tap GRAB ..."** ပုံစံ ပြောင်းလဲ + **စားပွဲအသစ် (Table +1) နေရာကို ညာနံရံဘေး**
ရွှေ့ပြီး ဝင်ပေါက်လမ်းကြောင်း ပွင့်လင်းစေပါသည်။
**Phase 6 (တတိယပိုင်း)** — **ဆိုင်အပြင်ဘက် မြို့ပြမြင်ကွင်း (Exterior City)** —
ဆိုင်ရှေ့ **လူသွားလမ်း (ပလက်ဖောင်း)** + **ကားလမ်း (အဖြူကြောင်း dashed line ပါ)** +
မျက်နှာချင်း **တိုက်ခန်း ၂ ခု (ပြတင်းပေါက်/တံငါ့/ဝင်ပေါက်)** + **ဓာတ်တိုင် ၄ တိုင်** +
**သစ်ပင် ၅ ပင်** တည်ဆောက်ပြီး — ဖောက်သည် AI က **ပလက်ဖောင်း အစွန်း ၂ ဘက်ကနေ
လမ်းလျှောက်လာပြီး ဆိုင်ထဲ ဝင်** (spawn နေရာ ၃ ခု + navmesh ချဲ့) —
စားပြီးလျှင် **ကိုယ်လာခဲ့သော ပလက်ဖောင်းနေရာသို့ ပြန်ထွက်** သွားပါသည်။
**v48 (NYC City Kit)** — အပြင်ဘက် မြို့ပြတစ်ခုလုံးကို **polyfork — New York City Kit** (82 parts — free) မှ ရွေးချယ်ထားသော **အဆောက်အအုံ 9 ခု / လမ်းပေါ် ပစ္စည်း 22 ကွက် / ကား 3 စီး / အမိုင်းပေါ် 3 ခု** ဖြင့် အချောထည် အစားထိုးပြီ — brownstone အတန်း၊ fire escape ပါ တိုက်များ၊ office / art-deco / postwar မျှတာ skyline၊ street lamp / traffic light / hot-dog cart / newsstand အပြည့်အစုံ — ဂိမ်းအတွက် **GLB တစ်ဖိုင်တည်း merge** (draw calls 61 သာ)။
**v49 (City Blueprint Layout 64×70)** — မြို့ပြအားလုံးကို **ပုံကြမ်းအသစ်** အတိုင်း ပြန်စီသည် — **လမ်းမကြီး ၂ သွယ်** (နောက်လမ်း + ရှေ့လမ်း — အလျား 64m အပြည့်အစုံ၊ dashed center line)၊ **အဆောက်အအုံ B1–B4** (ဆိုင်ရှေ့/နောက် လမ်းများ မျက်နှာမူ)၊ **Parking Lot ၂ ခု** (ဆိုင်ဘေးနှစ်ဖက် — အဖြူကြောင်း stall divider ၈ ကြောင်း + yellow-cab 5 / delivery-truck 1 / city-bus 1 စုစုပေါင်း ကား ၇ စီး)၊ **Entrance Path** (ဆိုင်တံခါးမှ ရှေ့လမ်းမအထိ 14m ကျယ် ဝင်ပေါက်လမ်းကြောင်း)၊ **props အသစ် ၄၀ ကွက်** (lamps 11 / trees 12 / benches / trash / hydrant / traffic-light 4 / hot-dog cart / newsstand စသည်) နှင့် မြို့နယ်အပြင်ဘက် **skyline towers 5 ခု** — instances 39→64 ဖြစ်သွားသော်လည်း **GLB merge တစ်ဖိုင်တည်း (draw calls 61 မပြောင်း)**။
**Story Mode (ဇတ်လမ်း အဆင့် ၁-၃)** — ဂိမ်းစတင်ခြင်းကို ဇတ်လမ်းဖြင့် ပြောင်းလဲသည် —
**ငွေ 10,000 ks** ဖြင့် လမ်းမပေါ်မှ စတင်ကာ **FOR SALE ဆိုင်းဘုတ် (5,000 ks)** ကို ဝယ် →
**ဗလာဆိုင်ခန်း** ထဲ **SHOP ခလုတ်** ဖြင့် မီးဖို/စားပွဲစုံ/အသားဗန်း ဝယ် →
**CLOSED→OPEN ဆိုင်းဘုတ်** နှိပ်ပြီး ဆိုင်ဖွင့် → ဖောက်သည်များ ဝင်လာသည် (အဆင့် ၄-၆ roadmap အတိုင်း ဆက်ရမည်)။
**Objective/HUD/ဆိုင်းဘုတ်များ မြန်မာစာ** ပြသည် (Noto Sans Myanmar font ထည့်သွင်းပြီး)။

> **မှတ်ချက်** — နေရောင် (DirectionalLight3D) က မျက်နှာကြက်အားဖြင့် အတွင်းပိုင်းကို
> မတိုက်တိုက်ရန် အရိပ်ချထားသည် — အတွင်းပိုင်း အလင်းရောင်က **မီးဆိုင်းများမှ
> နွေးရောင်** သက်သက်ဖြစ်ပြီး ဝင်ပေါက်မှ နေရောင် တစ်ပိုင်းသာ ဝင်သည်။
> ဖုန်း performance အတွက် **Shadow ကို အဓိက မီးသီး (LampDining) တစ်လုံးမှာသာ**
> ဖွင့်ထားပြီး ကျန်မီးများမှာ အရိပ် မပါပါ။

---

## ၁။ ဒီ Project မှာ ပါဝင်တဲ့ အကြောင်းအရာများ

**Phase 1 — Greybox**
- **ဆိုင်အတွင်းပိုင်း** — 8m (အလျား) × 6m (အနက်)၊ နံရံအမြင့် 3m၊ နံရံထု 0.2m၊ CSGBox3D တုံး 47 ခု (တံခါးရှေ့ လမ်းကြောင်း ပါ)
- **တံခါးဝင်ပေါက်** — ရှေ့နံရံ (တောင်ဘက်) တွင် 1.2m × 2.2m ဖွင့်ထားသည်
- **POS ကောင်တာ** — ကောင်တာ + POS စက် + ငွေသားသတင်းထား + နံရံပေါ် Menu Board
- **မီးဖိုချောင်** — Kitchen counter + မီးဖို + ရေခဲသိမ်း + ကပ်ပါစင်
- **စားပွဲခုံများ** — စားပွဲ ၃ ခု + ကုလားထိုင် ၆ ခု
- **နေရောင်** — DirectionalLight3D (အရိပ်ပါ) + ProceduralSky

**Phase 2 — Pick & Drop**
- **FPS Player** — CharacterBody3D + Camera3D + **RayCast3D** (Crosshair အလယ်မှ 2.6m တန်းထိုး) + **HoldPoint** (ကိုင်ထားရန် နေရာ)
- **Crosshair UI** — အလယ်ချွန်း (Pickable ချိန်လျှင် အပြာရောင်ပြောင်း) + ပစ္စည်းအမည် hint label
- **ကောက်ယူနိုင်သော ပစ္စည်း ၉ ခု** (RigidBody3D) — ပန်းကန် ၃၊ ခွက် ၃၊ ဟင်းခွက် ၂၊ သတင်းထား ၁
- **Highlight စနစ်** — ချိန်ထားသော ပစ္စည်းက emission အပြာရောင် လင်းလာသည်

**Phase 2 — Mobile Controls**
- **Virtual Joystick** (ဘယ်ဘက်အောက်ခြေ) — လက်မဖြင့် လမ်းလှည့်ခြင်း (analog — အနည်းဆွဲရင် ဖြည်းဖြည်း)
- **Touch Look** (ညာဘက် swipe) — လက်ချောင်းပွတ်ဆွဲပြီး camera ဘေးဘီဝဲယာ + အပေါ်အောက် လှည့်ကြည့်ခြင်း
- **Grab ခလုတ်** (TouchScreenButton) — ပစ္စည်း ကောက်ယူ/ချ + ချိန်ထားလျှင် **အရောင်တောက်လာမှု**
- **Jump ခလုတ်** (TouchScreenButton) — ခုန်ခြင်း
- **Multi-touch** — Joystick (ဘယ်လက်မ) + Look (ညာလက်ချောင်း) တပြိုင်နက် လုပ်နိုင်သည်
- Touchscreen မပါသော စက် (PC) မှာ Touch UI **အလိုအလျောက် ဖျောက်**ထားသည်
- **Renderer** — Desktop: Mobile (Vulkan) / Android: gl_compatibility (project.godot တွင် သတ်မှတ်ပြီးသား)

**Phase 3 — Cooking Mechanics (ချက်ပြုတ်စနစ်)**
- **ဒယ်အိုး (Pot)** — မီးဖိုပေါ်မှာ **StoveStation** (Area3D + Slot + Progress bar) — ပစ္စည်း လက်ခံသည်
- **အသားစိမ်း (Raw Meat)** — `item_meat.tscn` (Cookable script) — KitchenTop ပေါ်မှာ စတင်ရှိသည်
- **State Machine** — RAW (အသားစိမ်း) → COOKING (ချက်နေ) → COOKED (အသားကျက်) → BURNT (မီးပွား)
- **Timer** — `cook_time` (6 စက္ကန့်) ကြာလျှင် အသားကျက် 3D မော်ဒယ်လ် (အရွယ် + အရောင် + collision) ပြောင်းလဲသည်
- **Progress bar** — ဒယ်အိုးအပေါ်မှာ အစိမ်းရောင် (ချက်နေ) / အနီရောင် (ကျက်ပြီး မီးပွားနီးစပြု) ဖြည့်တက်သည်
- **Resume** — ချက်နေစဉ် ကောက်ယူလျှင် ချက်ခြင်း ရပ်သွားပြီး ကျန်အချိန်မှ ပြန်တင်ကာ ဆက်ချက်သည်
- **နေရာပြည့်စစ်ဆေးမှု** — ဒယ်အိုးထဲ ပစ္စည်းရှိနေလျှင် အသစ် လက်ခံမည် မဟုတ်ပါ (ပုံမှန် ပစ်ခြင်း ဖြစ်မည်)

**Phase 4 — Customer AI (ဖောက်သည် စနစ်)**
- **ဖောက်သည် NPC** — `customer.tscn` (CharacterBody3D + Capsule + OrderBubble) — တံခါးအပြင်မှ spawn
- **လမ်းကြောင်းရှာခြင်း** — `NavigationRegion3D` (procedural navmesh) + `NavigationAgent3D` — နံရံ/စားပွဲ/ကုလားထိုင်များ ရှောင်၍ လမ်းလျှောက်သည်
- **State Machine** — ENTERING → ORDERING (အော်ဒါမှာ) → WALKING_TO_SEAT → EATING → LEAVING → ဖျက်သိမ်း
- **အော်ဒါ Bubble** — ကောင်တာရှေ့ရောက်လျှင် ခေါင်းပေါ် Label3D "**1x Cooked Meat!**" ပေါ်သည်
- **Serve (ထမင်းတည်)** — ကျက်ပြီးအသားကို ဖောက်သည်ကို ချိန်ပြီး `E`/GRAB နှိပ် → ဖောက်သည် လက်ခံကာ စားပွဲဘေးသွား၍ စားပြီး ထွက်သွားသည်
- **စောင့်ချိန်** — `order_wait` (15s) အတွင်း မရလျှင် ဖောက်သည် ပြန်ထွက်သည်
- **ဖောက်သည် spawn** — 3 စက္ကန့်အပြီး ပထမဆုံး ဖောက်သည် လာပြီး 8 စက္ကန့် တစ်ကြိမ် (အများဆုံး 2 ယောက်)
- **အသားစိမ်း ပြန်ဖြည့်** — KitchenTop ပေါ် အသားစိမ်း လျှော့နေလျှင် 6 စက္ကန့် တစ်ကြိမ် အသစ် ထည့်ပေးသည် (ဂိမ်း loop မပြတ်ရန်)

**Phase 5 — Economy & Upgrades (ငွေရှင်းခြင်း + အဆင့်မြှင့်)**
- **ငွေ စနစ်** — `economy.gd` (group "economy") — စတင် **150 ks**၊ ဖောက်သည် စားပြီးတိုင်း **+100 ks** ဝင်သည်
- **Money HUD** — ညာအပေါ် **"Money: xxx ks"** label — ငွေပြောင်းတိုင်း signal ဖြင့် အလိုအလျောက် update
- **Upgrade ခလုတ် ၃ ခု** (ညာအပေါ် panel — mobile touch အလုပ်လုပ်သည်) —
  **Table +1 (300)** — စားပွဲ + ကုလားထိုင် ၂ ခု **ဆိုင်ထဲ runtime spawn** (`CSGBox3D.new()` code ဖြင့်) + စားရန်နေရာ +1 + navmesh ပြန်တည်ဆောက်
  **Fast Stove (400)** — ချက်ပြုတ်ချိန် **တစ်ဝက်** (`static var speed_multiplier`) + ဒယ်အိုး အနီရောင်ပြောင်း
  **Marketing (250)** — ဖောက်သည် spawn 8s → 4s + ကန့်သတ် +1 + ချက်ချင်း ဖောက်သည် တစ်ယောက် ခေါ်
- **ငွေမလုံလောက်လျှင်** — ခလုတ် disabled (မနှိပ်နိုင်) — ဝယ်ပြီးလျှင် "**Bought!**" ဖြစ်သည်
- **Signals** — `money_changed(amount)` + `upgrade_bought(id)` — UI ↔ Economy ↔ Manager ချိတ်ဆက်မှု သန့်သန့်

**Phase 6 (ပထမပိုင်း) — Interior Assets (အချောထည် 3D Model များ)**
- **အစားအသောက် models** — ပန်းကန် = CylinderMesh (အဝိုင်း) + ထမင်းလုံး · ခွက် = CylinderMesh + **TorusMesh** လက်ကိုင် + ကော်ဖီမျက်နှာပြင် · ဟင်းခွက် = CylinderMesh + ဟင်းရည် · သတင်းထား = BoxMesh + ဘေးနံရံ ၄ ခု · အသား = BoxMesh + **အဆီမျဉ်း ၂ မျဉ်း** (ကျက်ပြီးလျှင် ပျက်သည်)
- **မီးဖိုချောင် models** — မီးဖို သံပြား မျက်နှာပြင် (metallic material) + knobs ၂ ခု + ဒယ်အိုး rim + handles · POS စက် = base + မျက်နှာပြင် (m_screen) + keypad · ရေခဲသိမ်း handle · စင်ပေါ် ပုလင်း ၃ လုံး
- **ပရိဘောဂ** — စားပွဲတိုင်း **ဖြူရောင် tablecloth** + ကုလားထိုင်တိုင်း **နီရောင် cushion**
- **ဖောက်သည် humanoid** — ခြေထောက် (hip pivot နှစ်ခု) + ခန္ဓာကိုယ် capsule + လက် ၂ ခု + ခေါင်း + ဆံသား + မျက်စိ ၂ ခု — **shirt အရောင် ကျပန်း** (ဖောက်သည်တိုင်း မတူညီအောင်)
- **ထိုင်ခြင်း (sit)** — စားရန်နေရာ ရောက်လျှင် **ခုံဆီ tween ဖြင့် သွား** → ခန္ဓာကိုယ် အောက်ချ (−0.4m) → **ခြေထောက် ရှေ့သို့ ဖြူး** (စားပွဲအောက်) → စားပွဲဆီ မျက်နှာမူ → စားပြီး ခုံမှ ရပ် → ထွက်သည်
- **စနစ်များ မပျက်စီး** — Pick/Drop/Highlight/ချက်ပြုတ်/Customer AI/ငွေ — အားလုံး အလုပ်လုပ်ဆဲ (`check_scene` ဖြင့် အတည်ပြုပြီး)

**Phase 6 (ဒုတိယပိုင်း) — Interior Lighting + UI ပြင်ဆင်ချက်များ**
- **မျက်နှာကြက် (Ceiling)** — CSGBox3D (8.4 × 0.2 × 6.4) ကို y 3.1 မှာ ပိတ်သည် — နံရံအမြင့် 3m နှင့် ကပ်တွယ်။ နေရောင် အရိပ်က အတွင်းပိုင်းကို ဖုံးပြီး မီးဆိုင်းအလင်းသာ ကျန်သည်။ (navmesh raycast က y 1.6 မှ စစ်သဖြင့် ကြက်က လမ်းကြောင်း မထိခိုက်)
- **မီးဆိုင်း ၄ လုံး** — Cord (ကြိုး) + Shade (အစိမ်း enamel အဖုံး) + Bulb (emission နွေးရောင်) + **OmniLight3D** (အရောင် 1.0/0.82/0.58 — range 7m) — `Shop/Lamps/` အောက်မှာ LampDining / LampKitchen / LampCounter / LampEast
- **Shadow မူဝါဒ (ဖုန်း FPS)** — အရိပ်ကို **LampDining (စားပွဲအလယ်) တစ်လုံးမှာသာ** ဖွင့်ထားပြီး ကျန် ၃ လုံးမှာ အရိပ်မပါ — မီးသီးတိုင်း Shadow ဖွင့်လျှင် ဖုန်းများ ထစ်သည်
- **Ambient အနည်းငယ်** — Environment မှာ နွေးရောင် ambient (energy 0.28) ထည့်ထားသဖြင့် အတွင်းပိုင်း လုံးဝမည်းမနေပါ
- **ဖုန်း hint ပြင်ဆင်ချက်** — touchscreen စက်မှာ PC hint ("WASD / Arrows = Move ...") **အလိုအလျောက် ဖျောက်** + ပစ္စည်းချိန်လျှင် hint "**Tap GRAB**" / ကိုင်ထားစဉ် "**Tap GRAB to Drop / Put in Pot / Serve**" (PC မှာ ပုံမှန် "[E] ..." အတိုင်း) + hint စာသားမှာ **black outline** ထည့်ထားသဖြင့် အဖြူရောင် စားပွဲအပေါ်လည်း ဖတ်ရလွယ်သည်
- **Table +1 နေရာ ပြင်ဆင်ချက်** — စားပွဲအသစ်ကို **ညာနံရံဘေး (3.35, 0.9)** မှာ ထားသည် — အရင်နေရာက တံခါးတည့်တည့်ရှေ့မှာ ရှိလို့ ဖောက်သည် ဝင်ထွက်ရ ပိတ်ဆို့သည် (ဝင်ပေါက်လမ်းကြောင်း z 2.4..3.0 ကို လုံးဝ ဖွင့်ပေးသည်)

**Phase 6 (တတိယပိုင်း) — ဖုန်းမှာ ထစ်နေမှု (Stutter) ဖြေရှင်းချက်**

လမ်းလျှောက်တာ/ဘယ်ညာလှည့်တာ အခါ ထစ်နေတာရဲ့ **အကြောင်းရင်း ၃ ခု** တွေ့ပြီး ဖြေရှင်းပြီးပါပြီ —

1. **project.godot ထဲမှာ မြန်မာစာ comment များက parser ပျက်စေခဲ့သည်** — အရင် project.godot ထဲ ထည့်ထားသော မြန်မာစာ `#` comment များ (ဘာသာပြန် `—` မျဉ်းနှင့်အတူ) က Godot ရဲ့ project settings parser ကို အဲဒီနေရာမှာ ရပ်စေခဲ့သည်။ ဒါကြောင့် comment ရှိသည့် **နောက်ပိုင်း setting များ အားလုံး မဝင်ခဲ့ပါ** — အထူးသဖြင့် `renderer/rendering_method.mobile="gl_compatibility"` လည်း မဝင်ခဲ့လို့ **ဖုန်းမှာ Vulkan Mobile renderer** (ပိုလေးပြီး pipeline compile hitch ဖြစ်တတ်သည်) နဲ့ ပတ်ခဲ့တာပါ။ **ဖြေရှင်းချက်** — project.godot ထဲမှာ comment အားလုံး ဖယ်ရှားပြီး (စည်းမျဉ်း — project.godot မှာ comment မထည့်ရ) ဖိုင်အားလုံး regenerate လုပ်ခြင်း။
2. **Physics 60Hz ↔ ဖုန်း screen 90/120Hz mismatch** — player/customer ရွေ့လှုပ်မှုက `_physics_process` (60Hz) ထဲမှာ အလုပ်လုပ်ပြီး ဖုန်း screen က 90/120Hz ဖြစ်လို့ interpolation မပါရင် frame အများစုမှာ ရွေ့မှု မရှိဘဲ တစ်ဆက်တည်း ခုန်ပြသည် (တိုင်းတာချက်အရ — rendered frame 59% က မရွေ့ဘဲ နေ)။ **ဖြေရှင်းချက်** — project.godot မှာ `physics/common/physics_interpolation=true` (Godot 4.3+ လိုအပ်) + physics tick များကြား အနေအထားများကို frame တိုင်း ချောချော ဖြန့်ပြသည်။ Tween (ထိုင်/ရပ်) တွေက process-time ဖြစ်လို့ sit/stand tween စဉ် `physics_interpolation_mode = OFF` + ပြီးရင် `INHERIT + reset_physics_interpolation()` ပြန်ဖွင့်သည်။ spawn တွင်လည်း reset လုပ်သည်။
3. **Look yaw လှည့်မှု ပဋိပက္ခ** — interpolation ဖွင့်ပြီးရင် input event မှာ `rotate_y()` တိုက်ရိုက်ခေါ်လျှင် yaw က ထစ်သည် (တိုင်းတာချက် — cv 1.24)။ **ဖြေရှင်းချက်** — `player.gd` မှာ yaw delta ကို accumulator (`_look_yaw`) ထဲ စုပြီး `_physics_process` မှာ apply — physics-time transform ဖြစ်သွားလို့ interpolation က ချောအောင် ဖြန့်ပေးသည် (cv 0.18၊ step 0.00)။ Camera pitch (ဒေါင်လိုက်) ကတော့ camera node ပေါ်မှာ တိုက်ရိုက် apply — smooth ပါ။
4. **Shadow atlas အရွယ်** — `lights_and_shadows/positional_shadow/atlas_size.mobile=1024` ထည့်ထားပြီး ဖုန်း GPU ပေါ်မှာ မီးအရိပ် (LampDining) ကုန်ကျစရိတ် လျှော့သည်။

**တိုင်းတာချက် အတည်ပြုချက်** — headless test မှာ rendered frame တိုင်းရဲ့ ရွေ့လှုပ် delta ညီညာမှု (cv = std/mean) — လမ်းလျှောက်ခြင်း **1.18 → 0.00** (မရွေ့သော frame 59% → 0%)၊ မြင်ကွင်းလှည့်ခြင်း **1.24 → 0.18** — ဖုန်း 90/120Hz screen ပေါ်မှာ ချောမွေ့သွားမည်။

> **မှတ်ချက်** — Godot ဗားရှင်း 4.3+ (4.4 / 4.5 အပြည့်အဝ အကြံပြု) လိုအပ်သည်။ Godot "4.7" ဆိုသော ဗားရှင်း မရှိပါ — 4.3+ ဖြစ်ကတည်းက interpolation ပါဝင်ပြီးသားဖြစ်သည်။

---

## ၂။ လိုအပ်ချက်

- **Godot 4.3 ဒါမှမဟုတ် 4.3 ထက်ပိုသော ဗားရှင်း** (4.4 / 4.5 ကို အကြံပြုပါသည်)
- Download — https://godotengine.org/download (Standard version — .NET/Mono မလိုပါ)

---

## ၃။ Project ဖွင့်နည်း (အဆင့် ၄ ဆင့်)

1. ZIP ဖိုင်ကို ကြိုက်နှစ်သက်ရာ folder တစ်ခုတွင် **unzip** လုပ်ပါ (folder အမည်မပြောင်းလဲပါနဲ့ — `restaurant-sim-godot`)။
2. Godot Project Manager ဖွင့်ပြီး **Import** ခလုတ်နှိပ်ပါ။
3. `restaurant-sim-godot/project.godot` ကို ရွေးပြီး **Import & Edit** နှိပ်ပါ။
4. **F5** (Run Project) နှိပ်လျှင် ဆိုင်ထဲကို FPS ပုံစံ ဝင်ရောက်ပါမယ်။

> Import ပြီးလျှင် `.godot` folder နဲ့ `*.uid` ဖိုင်လေးတွေ အလိုအလျောက် ဖန်တီးပါမယ် — ဒါက engine ရဲ့ cache ဖြစ်ပြီး ပုံမှန်လုပ်ဆောင်ချက်ပါ။ UID နဲ့ဆိုင်သော warning လေးများ ပေါ်ရင် ဂရုမစိုက်ပါနဲ့ — scene ကို တစ်ကြိမ် save လုပ်လိုက်တာနဲ့ ပျောက်သွားပါမယ်။

> **PC မှာ Touch UI စမ်းကြည့်ချင်ရင်** — `player.tscn` ရဲ့ Player node ထဲ `force_touch_ui` checkbox ကို Inspector မှ ဖွင့်ပြီး run ကြည့်ပါ (Joystick နဲ့ ခလုတ်များ ပေါ်လာမည် — touch event မရှိသဖြင့် လက်တွေ့ ထိန်းချုပ်မှုကတော့ ဖုန်းပေါ်မှသာ ရမည်)။

---

## ၄။ ထိန်းချုပ်ခလုတ်များ

**PC (ကီးဘုတ် + Mouse)** —

| ခလုတ် | လုပ်ဆောင်ချက် |
|---|---|
| `W A S D` / မြှားတံများ | ရှေ့/နောက်/ဘယ်/ညာ လမ်းလှည့် |
| Mouse | မြင်ကွင်းကို ဘယ်-ညာ-အပေါ်-အောက် လှည့်ကြည့် |
| `Shift` | ပြေးခြင်း (Sprint) |
| `Space` | ခုန်ခြင်း |
| `E` | **ပစ္စည်း ကောက်ယူ / ချ / ဒယ်အိုးထဲ ထည့် / ဖောက်သည်ကို ထမင်းတည်** (interact) |
| `Esc` | Mouse ကို လွတ်လပ်စေခြင်း |
| Mouse click | Mouse ကို ပြန်သော့ခတ်ခြင်း |

**Mobile (touchscreen ပါသော ဖုန်း/တက်ဘလက်)** —

| ထိန်းချုပ်မှု | လုပ်ဆောင်ချက် |
|---|---|
| ဘယ်ဘက်အောက်ခြေ **Joystick** | လက်မဖြင့် ဆွဲပြီး လမ်းလှည့်ခြင်း (ဆွဲအားအတိုင်း မြန်နှုန်း) |
| ညာဘက်အလွတ် **Swipe/Drag** | မြင်ကွင်း ဘေးဘီဝဲယာ + အပေါ်အောက် လှည့်ကြည့်ခြင်း |
| **GRAB** ခလုတ် | ပစ္စည်း ကောက်ယူ / ချ / ဒယ်အိုးထဲ ထည့် / **ဖောက်သည်ကို ထမင်းတည်** (interact) |
| **JUMP** ခလုတ် | ခုန်ခြင်း (jump) |

> Crosshair က ပစ္စည်းတစ်ခုကို ချိန်လိုက်လျှင် — ပစ္စည်းက အပြာလင်းလာပြီး **GRAB ခလုတ်လည်း အပြာတောက်**လာမည်။ ခလုတ်ပေါ်မှ လက်နှိပ်ထားစဉ် လက်မသေးသေးရွေ့ရုံနဲ့ မြင်ကွင်း မလှည့်ပါ (ခလုတ်နယ်နိမိတ် စစ်ထားသည်)။
> **Phase 6 ဒုတိယပိုင်း** — ဖုန်းမှာ အပေါ်ဆုံး PC hint (WASD / Mouse...) မပေါ်တော့ပါ + ပစ္စည်းချိန်လျှင် hint က **"Tap GRAB"** (PC မှာ "[E] Pick Up") ဟု ပြမည်။

> In-game hint စာသားကို အင်္ဂလိပ်လို ရေးထားခြင်းမှာ Godot ရဲ့ default font ထဲမှာ
> မြန်မာစာ (Myanmar script) glyph များ မပါသဖြစ်သည်။ မြန်မာလို UI ပြချင်လျှင်
> မြန်မာ `.ttf` font တစ်ခုကို project ထဲ import လုပ်ပြီး theme သတ်မှတ်ရမယ်။

---

## ၅။ Mobile Controls အလုပ်လုပ်ပုံ (သင်ယူရန် အဓိကအပိုင်း)

```
Player
└─ TouchUI (CanvasLayer — touchscreen ရှိမှသာ ပေါ်မည်)
   ├─ Joystick (Control + virtual_joystick.gd — ဘယ်ဘက် 45% zone)
   ├─ GrabSlot (Control, ညာအောက် anchor)
   │  └─ GrabButton (TouchScreenButton, action = "interact")
   └─ JumpSlot (Control, ညာအောက် anchor)
      └─ JumpButton (TouchScreenButton, action = "jump")
```

**၁။ Virtual Joystick** — `virtual_joystick.gd` (Control) က `_input()` မှာ `InputEventScreenTouch` / `InputEventScreenDrag` ကို ဖမ်းသည်။ touch စတင်ရာ index ကို သီးသန့်မှတ်ထားပြီး (`_touch_index`) — အဲဒီ finger ရဲ့ drag တွေကိုပဲ လိုက်ယူသည်။ လက်မနေရာကို စက်ဝိုင်းဗဟိုနဲ့ ကွာဟမှု (offset) အဖြစ် တွက်ပြီး `max_radius` နဲ့ ကန့်ကာ `output` vector (-1..1) ထုတ်ပေးသည်။ `player.gd` က `_physics_process` မှာ `joystick.output` ကို ဖတ်ပြီး လမ်းလှည့်စေသည် — ဆွဲအားနည်းလေ ဖြည်းဖြည်းသွားလေ (analog)။ စက်ဝိုင်းနှစ်ခုကို `Control._draw()` ရဲ့ `draw_circle()` / `draw_arc()` ဖြင့် တိုက်ရိုက်ဆွဲထားခြင်းဖြစ်ပြီး ပုံဖိုင် မလိုပါ။

**၂။ Touch Look** — `player.gd` ရဲ့ `_unhandled_input()` မှာ ကျန်ရှိသော (joystick မယူထားသော) touch များကို စစ်သည်။ ညာဘက်အလွတ်နေရာမှာ touch စတင်လျှင် `_look_touch_index` မှတ်ပြီး အဲဒီ finger ရဲ့ `InputEventScreenDrag.relative` အတိုင်း `rotate_y()` + `camera.rotate_x()` လုပ်သည် (Mouse လှည့်တာနဲ့ တူညီသော logic)။

**၃။ TouchScreenButton** — Godot ရဲ့ touch အတွက် တမင်ပြုလုပ်ထားသော button node ဖြစ်သည်။ `action` property ကို သတ်မှတ်ထားလျှင် — လက်နှိပ်စဉ် အဲဒီ input action (interact / jump) ကို ဖြစ်စေသည်။ ဒါကြောင့် `player.gd` က **`Input.is_action_just_pressed()`** ဖြင့် poll လုပ်တဲ့အတွက် ကီးဘုတ် `E` (သို့) ဖုန်း GRAB ခလုတ် — နှစ်မျိုးလုံး ခလုတ်တစ်ခုတည်း code ကြောင်းပေါ် ရောက်သည်။ Button texture များက `assets/ui/` ထဲရှိ စက်ဝိုင်း PNG များဖြစ်ပြီး `texture_pressed` က နှိပ်ထားစဉ် ပြောင်းပြသည်။

**၄။ Grab ခလုတ် အရောင်တောက်ခြင်း** — `_update_interaction()` က RayCast3D ချိန်ထားသော ပစ္စည်းရှိ/မရှိ (သို့) လက်ထဲ ကိုင်ထားမှုရှိ/မရှိ ကြည့်ပြီး `grab_btn.texture_normal` ကို ပုံမှန် (အမည်း) / active (အပြာ) texture ကြား ပြောင်းပေးသည်။

**၅။ အရေးကြီး setting များ** (project.godot) —
- `input_devices/pointing/emulate_mouse_from_touch=false` — touch ကို mouse အဖြစ် မပြောင်းစေရန် (မလုပ်ရင် camera နှစ်ချက် လှည့်သွားမည်!)
- `display/window/handheld/orientation=4` — ဖုန်းမှာ **landscape (sensor)** အတွက်
- Buttons များကို **anchored Control slot** များဖြင့် ဖုံးထားခြင်းက screen အရွယ်အစားမျိုးစုံ (720p / 1080p ဖုန်း) မှာလည်း ညာအောက်ခြေမှာ မှန်ကန်စွာ ရှိနေစေသည်

---

## ၆။ Pick & Drop စနစ် အလုပ်လုပ်ပုံ

```
Camera3D
├─ RayCast3D        → Crosshair အလယ်မှ ရှေ့သို့ 2.6m တန်းထိုး (collision_mask = 1)
└─ HoldPoint        → ကိုင်ထားသော ပစ္စည်း တပ်ရန် နေရာ (ညာဘက် 0.35m၊ အောက် 0.25m၊ ရှေ့ 0.7m)
```

**အဆင့် ဆင့် အလုပ်လုပ်ပုံ** —

1. **ချိန်ခြင်း** — `player.gd` ၏ `_update_interaction()` က physics frame တိုင်း `ray.get_collider()` ကို စစ်သည်။ ထိထားသော object က `Pickable` ဖြစ်လျှင် crosshair အပြာပြောင်းပြီး `set_highlight(true)` ခေါ်သည်။
2. **Highlight** — `pickable.gd` ထဲ `set_highlight()` က မူလ material ကို duplicate လုပ်ပြီး `emission` (အပြာ) ဖွင့်ပေးသည် — မူလ material ကို မထိခိုက်အောင် duplicate လုပ်ထားခြင်း အရေးကြီးသည်။
3. **ကောက်ယူခြင်း** — `E` (သို့) Grab နှိပ် → `_pick_item()` → `pick_up(hold_point)`:
   - `freeze = true` (physics ရပ်) + `collision_layer/mask = 0` (RayCast မှ မမြင်ရန်)
   - `reparent(hold_point)` — Node အသစ်၏ အောက်သို့ ရွှေ့ပြီး camera နောက်လိုက် သွားမည်
4. **ချခြင်း** — ထပ်နှိပ် → `_drop_item()` → `drop(toss_velocity)`:
   - `reparent(get_tree().current_scene)` — Scene ထဲ ပြန်ထည့်
   - `freeze = false` + collision ပြန်ဖွင့် + ရှေ့သို့ အနည်းငယ် ပစ် (`TOSS_VELOCITY`)

> **သတိပြုရန်** — ကိုင်ထားစဉ် ပစ္စည်းရဲ့ collision layer က 0 ဖြစ်နေတာက ၂ မျိုးလုပ်ပေးသည် — (၁) RayCast က ကိုင်ထားသော ပစ္စည်းကိုယ်ထဲ မထိုးတော့ဘဲ နောက်ကျောရှိ အရာတွေကို ချိန်နိုင်၊ (၂) Player capsule နဲ့ မတိုက်မိ။ ပစ္စည်းများတွင် **continuous collision detection (CCD)** ဖွင့်ထားသည် — မြန်မြန်ကျရင် ကြမ်းပြင်/စားပွဲထဲ ထွင်းဖောက်မသွားရန်။

---

## ၆-ချ။ Cooking စနစ် အလုပ်လုပ်ပုံ (Phase 3 — သင်ယူရန် အဓိကအပိုင်း)

```
StoveStation (Node3D + stove.gd — မီးဖိုပေါ်၊ position 1.4, 0, -2.5)
├─ PotBody (CSGBox3D — ဒယ်အိုး, use_collision)
├─ Slot (Marker3D — ပစ္စည်း ချထားမည့် နေရာ)
├─ CookArea (Area3D + BoxShape — ပစ်ချလိုက်သော ပစ္စည်း ဖမ်းရန်)
└─ ProgressBG / ProgressFill (MeshInstance3D — ချက်မှု progress bar)

ItemMeat (RigidBody3D + cookable.gd — class_name Cookable extends Pickable)
└─ Mesh (CSGBox3D) + CollisionShape3D  ← state ပြောင်းလျှင် အရွယ်/အရောင် ပြောင်းသည်
```

**State Machine (cookable.gd)** —

```
RAW (အသားစိမ်း) ──ဒယ်အိုးပေါ် တင်──▶ COOKING (Timer စတင်, cook_time=6s)
COOKING ──cook_time ကြာ──▶ COOKED (အသားကျက် မော်ဒယ်လ် ပြောင်း + burn_time=8s စတင်)
COOKING ──ကောက်ယူ/ဖယ်──▶ ရပ်တန့် (remaining_time သိမ်း) ──ပြန်တင်──▶ ကျန်အချိန်မှ ဆက်ချက်
COOKED ──burn_time ကြာ──▶ BURNT (မီးပွား — ပြန်ချက်လို့ မရတော့ပါ)
```

**အဆင့်ဆင့် အလုပ်လုပ်ပုံ** —

1. **ဒယ်အိုးထဲ ထည့်ခြင်း (၂ လမ်းကြောင်း)** —
   - **ချိန်ပြီး ထည့်** — လက်ထဲပစ္စည်းကိုင်ထားစဉ် ဒယ်အိုးကို ချိန်လျှင် hint "**[E] Put in Pot**" ပြသည် (ဖုန်းမှာ "**Tap GRAB to Put in Pot**" — Phase 6 ဒုတိယပိုင်း)။ `E`/GRAB နှိပ် → `player.gd` ၏ `_drop_item()` က ray collider ရဲ့ မိဘများထဲမှ **`receive_item()`** method ပါသော station ကို **duck-typing** (`has_method()`) ဖြင့် ရှာသည် — class type မထည့်ဘဲ ချိတ်ဆက်ခြင်းမှာ script ချိတ်ဆက်မှု ခံနိုင်ရည်ရှိသည်။
   - **ပစ်ချ၍ ဖမ်း** — ဒယ်အိုးဘက် ပစ်လိုက်လျှင် **CookArea (Area3D)** ၏ `body_entered` က ဖမ်းသည် (ဒယ်အိုးကိုယ်ရဲ့ StaticBody ကို `is RigidBody3D` စစ်ခြင်းဖြင့် လျစ်လျူရှုသည်)။
2. **Slot ချထားခြင်း** — `stove.gd` ၏ `_place_in_slot()` က ပစ္စည်းကို `freeze = true` ဖြင့် ဒယ်အိုးအပေါ် တည်ငြိမ်စွာ ချပြီး — ချက်နိုင်သော ပစ္စည်းလျှင် (`has_method("notify_on_heat")`) **အပူပေးသည်**။ ပန်းကန်လို မချက်နိုင်သော ပစ္စည်းလျှင် ဒယ်အိုးထဲ ချသာ ချသည်။
3. **ချက်ခြင်း (Timer & State Machine)** — `cookable.gd` ထဲ Timer တစ်လုံးဖြင့် **RAW → COOKING → COOKED → BURNT** ကူးပြောင်းသည်။ `cook_time` ကြာလျှင် `_apply_model()` က **mesh အရွယ် + material အရောင် + collision shape** ကို တစ်ပြိုင်တည်း ပြောင်းလိုက်သည် — ဒါက "3D မော်ဒယ်လ် ပြောင်းလဲခြင်း" ဖြစ်သည် (state ပြောင်းချိန်မှသာ တစ်ခါလုပ် — တစ် frame တိုင်း မလုပ်ရန် အရေးကြီး)။
4. **Progress bar** — `stove.gd` ၏ `_process()` က **ချက်နေစဉ်သာ** `get_cook_progress()` ဖတ်ပြီး bar ဖြည့်တက်သည် (အစိမ်း = ချက်နေ / အနီ = ကျက်ပြီး မီးပွားနီးစပြု)။ တန်ဖိုးမပြောင်းလျှင် set မလုပ်တာမှာ Phase 2 ထစ်တာ သင်ခန်းစာအတိုင်းပါ။
5. **ကောက်ယူခြင်း / Resume** — ချက်နေစဉ် ကောက်လျှင် `cookable.gd` ၏ `pick_up()` override က **ချက်ခြင်း ရပ် + ကျန်အချိန် သိမ်း**သည်။ `stove.gd` က item ရဲ့ **parent** ပြောင်းသွားမှု (HoldPoint အောက်ရောက်မှု) ကို `_physics_process` မှာ စစ်ကာ ဒယ်အိုးမှ ဖယ်လိုက်တာ သိရှိသည် — Area3D event ordering အပေါ် မမှီခိုတော့ပါ။ ပြန်တင်လျှင် ကျန်အချိန်မှ **ဆက်ချက်**သည်။
6. **နေရာပြည့်ခြင်း** — ဒယ်အိုးထဲ ပစ္စည်းရှိနေလျှင် `receive_item()` က `false` ပြန်သည် → player က ပုံမှန် ပစ်ခြင်း လုပ်မည်။

> **ချိန်ညှိနိုင်သည်** — `item_meat.tscn` ရဲ့ ItemMeat node (သို့) Inspector မှ `cook_time` / `burn_time` (စက္ကန့်) ကို ပြောင်းကြည့်ပါ။ ချက်ပြုတ်မြန်စေရန် 1–2 စက္ကန့် အထိ လျှော့ကြည့်နိုင်သည်။

---

## ၆-ဇ။ Customer AI အလုပ်လုပ်ပုံ (Phase 4 — သင်ယူရန် အဓိကအပိုင်း)

```
CustomerManager (Node3D + customer_manager.gd — ဖောက်သည် spawn/စီမံခန့်ခွဲ)
├─ NavRegion (NavigationRegion3D — procedural navmesh)
└─ Customer ×2 (CharacterBody3D + customer.gd)
   ├─ CollisionShape3D (Capsule — collision_layer = 2)
   ├─ Visual (Node3D — Phase 6 humanoid)
   │  ├─ LegL/LegR (hip pivots) + Body + ArmL/ArmR + Head + Hair + EyeL/EyeR
   └─ OrderBubble / NavAgent / WaitTimer

State Machine (customer.gd)
ENTERING (တံခါးအပြင် → ကောင်တာရှေ့ လမ်းလျှောက်)
→ ORDERING (bubble "1x Cooked Meat!" + order_wait=15s စောင့်ဆိုင်ရှင်ကို)
   ├─ ကျက်ပြီးအသား လက်ဆောင်ရရှိ → WALKING_TO_SEAT (စားပွဲဘေး နေရာဆီ)
   │   → EATING (eat_time=6s — bubble "Yummy!") → LEAVING (ဆိုင်မှ ထွက်) → ဖျက်သိမ်း
   └─ order_wait ကြာလျှင် ထမင်းမရ — စိတ်ပျက်ပြီး ပြန်ထွက်သည်
```

**အဆင့်ဆင့် အလုပ်လုပ်ပုံ** —

1. **Navmesh (procedural — ကိုယ်တိုင်တည်ဆောက်ခြင်း)** — `customer_manager.gd` ၏ `_startup()` က game စတင်ရာတွင် 0.25m grid cell တစ်လုံးချင်းစီကို **physics raycast** (အထက် y=1.6 မှ အောက် y=-0.1 သို့) ဖြင့် စစ်သည် — floor/door-path top (y≈0) ကို တွေ့လျှင် **လမ်းသွားနိုင် cell**၊ စားပွဲ/ကုလားထိုင်/နံရံ top (y ≥ 0.4) ကို တွေ့လျှင် **မလျှောက်နိုင် cell** (items/player ကို `exclude` ဖြင့် ချန်လှပ်သည်)။ walkable cells များကို **quad polygon များ** အဖြစ် `NavigationMesh.vertices + add_polygon()` ဖြင့် ထည့်ကာ `NavRegion` ကို ပြန်သတ်မှတ်ပြီး `map_force_update()` ဖြင့် ချက်ချင်း sync လုပ်သည်။
   > **ဘာကြောင့် Recast bake မသုံးသနည်း** — Godot 4.5 ၏ runtime bake (`NavigationRegion3D.bake_navigation_mesh()` / `NavigationServer3D.parse_source_geometry_data()`) သည် ပစ္စည်းများ ထပ်နေသော ဤ greybox scene တွင် **walkable islands များ ပြတ်တောက်နေ**တတ်သည် — physics အရ လမ်းကြောင်းကျယ်ကျယ်ရှိလည်း polygon seam ကြောင့် path မရသည်။ raycast-grid နည်းက ရိုးရိုးရှင်းသော်လည်း လမ်းကြောင်းများ **100% ယုံကြည်စိတ်ချရသည်**။ မိမိ scene မှာ bake ကို စမ်းကြည့်ချင်ရင် ခေါ်ကြည့်ပြီး `map_get_path()` နဲ့ စစ်ကြည့်ပါ။
2. **လမ်းလျှောက်ခြင်း** — `NavigationAgent3D.target_position` သတ်မှတ်ပြီး `_physics_process()` တွင် `get_next_path_position()` (နောက်ထပ် waypoint) ဆီ `velocity` ဖြင့် သွားသည် (direction ရဲ့ y ကို ဖြုတ်ကာ အပြားပြားလျှောက်သည်)။ path အပြီး (`is_navigation_finished()`) → state ကူးပြောင်းသည်။ မှတ်ချက် — target set ပြီး ပထမ ၂ frame ကို စောင့်တာ — nav map sync မပြီးသေးခင်း မှားပြီးပြီ မဖြစ်စေရန်။
3. **အော်ဒါ လက်ခံခြင်း (duck-typing — Phase 3 သင်ခန်းစာ ဆက်)** — ဖောက်သည်လည်း **station တစ်ခု**! `receive_item()` + `station_hint()` method များ ပါသဖြင့် player.gd က class type မကြည့်ဘဲ ချိတ်ဆက်နိုင်သည်။ ကျက်ပြီးအသားကိုင်၍ ဖောက်သည်ကို ချိန်လျှင် hint "**[E] Serve**" ပြသည် (ဖုန်းမှာ "**Tap GRAB to Serve**") (`[E] Put in Pot` နည်းတူ)။ `E`/GRAB → အသားကို ဖောက်သည် **ကိုယ်ပိုင်ကိုင်ဆောင်** (`freeze + reparent(customer)` — သွားရင်းနှင့် အတူ သွားသည်) → စားပွဲဘေး နေရာဆီ သွား၍ စားသည် (စားပြီး အသား ပျောက်သည်)။ အသားစိမ်း (သို့) ORDERING မဟုတ်စဉ် လျှင် `false` ပြန်ကာ လက်မခံ — ပုံမှန် ပစ်ခြင်း ဖြစ်မည်။
4. **Timer တစ်လုံးတည်း နှစ်မျိုးသုံး** — `WaitTimer` က state အလိုက် ဆောင်ရွက်သည် — ORDERING စဉ် timeout → ပြန်ထွက် / EATING စဉ် timeout → စားပြီး ထွက်။ Timer node အသစ် ဖန်တီးစရာ မလိုတာ — ရိုးရှင်းပြီး မှတ်မိလွယ်သည်။
5. **ဖောက်သည် spawn** — `first_spawn_delay` (3s) အပြီး ပထမ ဖောက်သည် တံခါးအပြင် (SPAWN_SPOT) မှ ပေါ်လာပြီး `spawn_interval` (8s) တစ်ကြိမ် `max_customers` (2) အထိ ဆက်လာသည် (`stop_spawning()` — test/debug အတွက် ရပ်တန့်နိုင်သည်)။
6. **အသားစိမ်း ပြန်ဖြည့် (supply loop)** — `meat_respawn_time` (6s) တစ်ကြိမ် KitchenTop ပေါ် အသားစိမ်း အရေအတွက်ကို **`cookable` group** ဖြင့် ရေတွက်ပြီး `meat_max` (2) အောက် လျှော့နေလျှင် `item_meat.tscn` အသစ် instantiate ကာ ထည့်သည် — ဖောက်သည် စားပြီး အသား ပျောက်သွားတာနဲ့ အစားထိုး ပေါ်လာမည်။
7. **RayCast လွှာ (collision layers)** — ဖောက်သည် `collision_layer = 2` (player နှင့် ထိတွေ့မှု physics မရှိ — ဖြတ်သွားနိုင်)၊ player ၏ RayCast3D `collision_mask = 3` (layer 1+2) — ဖောက်သည်ကို **ချိန်နိုင်သော်လည်း** ဖောက်သည် လမ်းမပိတ်နိုင် — NPC များ မည်သည့်အခါမှ ပိတ်မကျရန်။

> **ချိန်ညှိနိုင်သည်** — `customer_manager.gd` export များ (`spawn_interval`, `max_customers`, `meat_max`, `first_spawn_delay`) နှင့် `customer.gd` export များ (`move_speed`, `order_wait`, `eat_time`, `meal_price`) ကို Inspector မှ ပြောင်းကြည့်ပါ။

---

## ၆-ဏ။ Economy & Upgrades အလုပ်လုပ်ပုံ (Phase 5 — သင်ယူရန် အဓိကအပိုင်း)

```
Economy (Node + economy.gd — group "economy" — ငွေ state တစ်ခုတည်း)
├─ money: 150 (start) — signal money_changed(amount)
├─ PRICES {extra_table: 300, fast_stove: 400, marketing: 250}
└─ buy_upgrade(id) → upgrade_bought(id) signal

ShopUI (CanvasLayer + shop_hud.gd — ညာအပေါ် HUD)
├─ MoneyLabel ("Money: 150 ks")
└─ UpgradePanel (VBoxContainer)
   ├─ BuyTable  / BuyStove / BuyMarketing (Button — touch အလုပ်လုပ်)

CustomerManager (customer_manager.gd — upgrade_bought ကို နားထောင်ပြီး အကျိုးဆက် ကျင့်သုံး)
```

**အဆင့်ဆင့် အလုပ်လုပ်ပုံ** —

1. **ဝင်ငွေ** — ဖောက်သည် စားပြီး (`customer.gd` ၏ `_finish_eating()`) → `manager.customer_paid(meal_price=100)` → Economy ၏ `add_money()` → `money_changed` signal → HUD label update။ **ငွေရှင်း logic သည် customer ထဲ မရှိဘဲ manager တဆင့် economy ထဲ ရောက်သည်** — state တစ်ခုတည်း နေရာတစ်ခုထဲ (single source of truth)။
2. **Upgrade ဝယ်ခြင်း (signal လင့်ခ် ၃ ဆင့်)** — ခလုတ်နှိပ် → `economy.buy_upgrade(id)` (ငွေစစ် + နှုတ်) → `upgrade_bought(id)` signal → **(ခ) customer_manager** `add_table()` / `apply_fast_stove()` / `apply_marketing()` က ဂိမ်းကမ္ဘာကို ပြောင်းလဲသည် → **(ခ) shop_hud** က ခလုတ် text/disabled update။ UI, state, world — သီးသန့် သုံးပုံစံ (separation of concerns)။
3. **Table +1 (runtime spawn)** — `add_table()` က `CSGBox3D.new()` ဖြင့် တုံးများ ဆောက်သည် (scene file မလို — size/position/material code ထဲမှာ) — Table4 + Pole + Base + ကုလားထိုင် (Seat/Back) ×၂။ **နေရာက ညာနံရံဘေး (3.35, 0.9)** — တံခါးတည့်တည့်ရှေ့ မဟုတ်အောင် (Phase 6 ဒုတိယပိုင်း ပြင်ဆင်ချက်)။ `use_collision = true` ထည့်လိုက်လျှင် physics အတားအဆီး ဖြစ်သွားပြီး — **`_build_navmesh()` ကို ပြန်ခေါ်** (deferred) — ဖောက်သည်များ စားပွဲအသစ်ကို ရှောင်လမ်းကြောင်း သိသွားသည်။ `eat_spots` array ထဲ နေရာအသစ် + `max_customers += 1`။
4. **Fast Stove (static var)** — `cookable.gd` ထဲ **`static var speed_multiplier := 1.0`** — upgrade ဝယ်လျှင် `Cookable.speed_multiplier = 0.5` — **static var ဖြစ်လို့ script class တစ်ခုလုံး** (ရှိပြီးသား + အနာဂတ် အသားအားလုံး) ချက်ချိန် တစ်ဝက် ဖြစ်သည်။ ဒယ်အိုးမှာ material အသစ် ချကာ အနီရောင်ပြောင်းသည် (မှတ်ချက် — PotBody ၏ မူလ material သည် POS machine နှင့် **မျှဝေထား**သဖြင့် မျှဝေတာ မပြင်ဘဲ အသစ်ဆောက်သည် — shared resource mutation ရှောင်ရန်!)။
5. **Marketing** — `spawn_interval = 4` + `max_customers += 1` + ချက်ချင်း `spawn_customer()` — ခလုတ်နှိပ်တာနဲ့ ချက်ချင်း ဖောက်သည် ဝင်လာတာ မြင်ရသည်။
6. **ခလုတ် disabled logic** — `can_afford(id)` က ငွေ + ဝယ်ပြီးမှု နှစ်ခုလုံး စစ်သည် — `money_changed` တိုင်း `_refresh_buttons()` ပြန်တွက်ကာ ငွေရလျှင် ပိတ်ထားသော ခလုတ် အလိုအလျောက် ပြန်ဖွင့်သည်။
7. **UI စာသား အင်္ဂလိပ်လို** — Godot default font ထဲ မြန်မာ glyph မပါသဖြင့် (အပေါ်ပိုင်း ၄ မှာ ရှင်းပြချက်ရှိ)။

> **ချိန်ညှိနိုင်သည်** — `economy.gd` ၏ `PRICES` / `money` (စတင်ငွေ) နှင့် `customer.gd` ၏ `meal_price` ကို ပြောင်းကာ ဂိမ်းစီးပွားရေး ချိန်ကြည့်ပါ။ Upgrade အသစ် ထပ်ထည့်ချင်ရင် — PRICES ထဲ ထည့် + manager ၏ `_on_upgrade_bought()` match branch ထည့် + ShopUI panel ထဲ ခလုတ် ထပ်ဆောက်ပါ။

---

## ၆-တ။ Interior Assets အလုပ်လုပ်ပုံ (Phase 6 ပထမပိုင်း — သင်ယူရန် အဓိကအပိုင်း)

**ရည်ရွယ်ချက်** — Greybox ပုံစံ (တုံးရိုးရိုး) မှ **မြင်ရလှသော အချောထည် model များ** သို့ အစားထိုးခြင်း။
အပြင်က ကျပန်း 3D model ဖိုင်များ မလိုဘဲ — **Godot built-in primitive mesh များ** (CylinderMesh,
TorusMesh, SphereMesh, CapsuleMesh, BoxMesh) + **multi-part composition** (အပိုင်းသီးသန့်များ စုစည်း) ဖြင့်
တည်ဆောက်ထားသည် — license စိုးရိမ်စရာ မရှိ + ဖိုင်အရွယ်အစား သေးသည် + code ဖြင့် အပြည့်အစည်း ထိန်းချုပ်နိုင်သည်။

```
ပစ္စည်း scene ဖွဲ့စည်းပုံ (Phase 6 — build_item_tscn အသစ်)
ItemPlate (RigidBody3D + pickable.gd)
├─ Mesh (MeshInstance3D + CylinderMesh — highlight ချိန်ရာ အဓိက)
├─ Decor (Node3D — အလှဆင် အပိုင်းများ)
│  └─ Part0 (MeshInstance3D — ထမင်းလုံး SphereMesh)  ← collision မရှိ
└─ CollisionShape3D (BoxShape3D — physics)
```

**အဆင့်ဆင့် အလုပ်လုပ်ပုံ** —

1. **Main mesh နှင့် Decor ခွဲခြင်း** — ပစ္စည်းတိုင်းမှာ **Mesh** (highlight/ချက်ပြုတ် logic က ကိုင်တွယ်ရာ) နှင့် **Decor** (အလှဆင်သက်သက်) ခွဲထားသည်။ Decor အပိုင်းများသည် **MeshInstance3D + collision မပါ** — ဒါကြောင့် RayCast3D က ဖြတ်သန်းသွားနိုင်ပြီး navmesh/proximity စနစ်များ မထိခိုက်ပါ (ဒါက အချောထည် ထည့်ရာမှာ အရေးအကြီးဆုံး စည်းမျဉ်း!)။
2. **Duck-typing mesh access** — `pickable.gd` ထဲ `mesh` ကို `GeometryInstance3D` အဖြစ် ကြေညာပြီး — CSGBox3D (`material` property ရှိ) ဖြစ်စေ MeshInstance3D (mesh ၏ material ကို ယူရသည်) ဖြစ်စေ **`"material" in mesh`** duck-typing ဖြင့် မူလ material ရှာသည် — model type မျိုးစုံ ခံနိုင်ရည်ရှိသည်။ `cookable.gd` မှာတော့ meat ၏ mesh သည် CSGBox3D ဆက်ရှိရမှာမို့ `mesh as CSGBox3D` cast ဖြင့် `size` ပြောင်းသည် (အသား ကျက်လျှင် ကြီးလာသည်)။
3. **အသား အဆီမျဉ်း** — `item_meat.tscn` Decor ထဲ အဆီမျဉ်း ၂ မျဉ်း — `cookable.gd` ၏ `_become_cooked()` က **`Decor.visible = false`** — အသားစိမ်းမှာ အဆီပါ၊ ကျက်ပြီး အဆီပျောက် (state အလိုက် model ပြောင်းတဲ့ နောက်ထပ် နမူနာ)။
4. **ဖောက်သည် Visual hierarchy** — `customer.tscn` ထဲ အားလုံးကို **Visual (Node3D)** အောက် စုသည် — ခြေထောက် ၂ ခုမှာ **hip pivot** (LegL/LegR Node3D — child mesh က hip အောက်မှာ ကပ်နေ)။ ထိုင်လျှင် pivot ကို `rotation.x = -90°` လှည့်လိုက်တာနဲ့ ခြေ ရှေ့သို့ ဖြူးသည် (pivot မရှိရင် ခြေအလယ်မှာ လှည့်ပြီး ပုံစံ ပျက်သွားမည်)။
5. **ထိုင်ခြင်း (sit tween)** — စားရန်နေရာ ရောက်လျှင် — ခြေဖြူး → **tween** ဖြင့် ခုံနေရာသို့ 0.45s ရွှေ့ + ခန္ဓာကိုယ် `position.y −0.4` → ရောက်ပြီး စားပွဲဆီ **မျက်နှာမူ** (`atan2` ဖြင့် yaw) → စားပြီး `position.y 0` ပြန် + စားရန်နေရာသို့ ပြန် → လမ်းလျှောက်ထွက်။ ခုံနေရာများကို manager က **`spot_chairs` / `spot_tables` မြေပုံ** (Dictionary — Vector3 key) ဖြင့် သိမ်းထားသည် — စားရန်နေရာ အသစ် ထည့်လျှင် မြေပုံထဲ ထည့်ရုံသာ။
6. **shirt ကျပန်း** — `customer.gd` `_ready()` မှာ `Color.from_hsv(randf(), 0.55, 0.72)` ဖြင့် material အသစ် ဖန်တီးပြီး Body + Arms များသို့ `material_override` — **တစ်ယောက်နဲ့တစ်ယောက် အရောင်မတူ** (မျှဝေ material မပြင်ရန် အသစ်ဆောက်တာ — shared resource mutation ရှောင်ရန်)။
7. **မျှဝေ material သတိ** — `m_pos` စသော materials များက node များစွာ မျှဝေသုံးသည် — တစ်နေရာရဲ့ အရောင် ပြောင်းချင်လျှင် မျှဝေတာ မပြင်ဘဲ `StandardMaterial3D.new()` အသစ် ဆောက်ပြီး ချပါ (Phase 5 Fast Stove မှာလည်း ဒီနည်း သုံးထားသည်)။

> **ချိန်ညှိနိုင်သည်** — `ITEM_MODELS` (build script ထဲ) တန်ဖိုးများ ပြောင်းကာ ပစ္စည်း ပုံသဏ္ဌာန်/အရောင် ချိန်ကြည့်ပါ။ ဖောက်သည်အရွယ် `SIT_SINK` (ထိုင်အနိမ့်) / `customer.tscn` ထဲ mesh positions များ ပြောင်းကြည့်ပါ။ Decor အပိုင်း ထပ်ထည့်ချင်လျှင် — collision မပါရင် ဘယ်နရကိုမဆို လုံခြုံသည်။

---

## ၇။ ဖိုင်ဖွဲ့စည်းပုံ

```
restaurant-sim-godot/
├─ project.godot        → Project settings (Mobile renderer, input map, touch settings)
├─ README.md            → ဒီလမ်းညွှန်
├─ assets/
│  └─ ui/
│     ├─ btn_grab.png / btn_grab_active.png     → GRAB ခလုတ် texture (ပုံမှန်/တောက်)
│     └─ btn_jump.png / btn_jump_active.png     → JUMP ခလုတ် texture
├─ scenes/
│  ├─ main.tscn         → ဆိုင် (အချောထည် interior) + နေရောင် + Player + ပစ္စည်း ၁၀ ခု + StoveStation + CustomerManager (NavRegion) + Economy + ShopUI
│  ├─ player.tscn       → FPS Player (Camera + RayCast3D + HoldPoint + Crosshair + TouchUI)
│  ├─ customer.tscn     → ဖောက်သည် NPC (Visual hierarchy — ခြေ/လက်/ဆံ/မျက်စိ + OrderBubble + NavAgent + WaitTimer)
│  ├─ item_plate.tscn   → ပန်းကန် (CylinderMesh + ထမင်းလုံး Decor — RigidBody3D + Pickable)
│  ├─ item_cup.tscn     → ခွက် (CylinderMesh + TorusMesh လက်ကိုင် + ကော်ဖီ)
│  ├─ item_bowl.tscn    → ဟင်းခွက် (CylinderMesh + ဟင်းရည်)
│  ├─ item_tray.tscn    → သတင်းထား (BoxMesh + ဘေးနံရံ ၄ ခု)
│  └─ item_meat.tscn    → အသားစိမ်း (BoxMesh + အဆီမျဉ်း Decor — Cookable — ချက်ပြုတ်နိုင်သည်)
└─ scripts/
   ├─ player.gd         → FPS movement + Pick/Drop/Put in Pot/Serve + Touch look (မြန်မာ comment)
   ├─ pickable.gd       → ကောက်ယူနိုင်သော ပစ္စည်း script (class_name Pickable — mesh duck-typing)
   ├─ cookable.gd       → ချက်ပြုတ်နိုင်သော ပစ္စည်း — Timer & State Machine (extends Pickable — static speed_multiplier)
   ├─ stove.gd          → ချက်ပြုတ် Station — ဒယ်အိုး + ပစ္စည်း လက်ခံ + progress bar
   ├─ customer.gd       → ဖောက်သည် NPC — State Machine + လမ်းလျှောက် + Serve လက်ခံ + ထိုင်/ရပ် + shirt ကျပန်း + ငွေပေးသနား
   ├─ customer_manager.gd → ဖောက်သည် spawn + နေရာခွဲဝေ (spot_chairs/spot_tables မြေပုံ) + procedural navmesh + Upgrade အကျိုးဆက်များ
   ├─ economy.gd        → Phase 5 — ငွေ state + buy_upgrade + signals (group "economy")
   ├─ shop_hud.gd       → Phase 5 — Money label + Upgrade ခလုတ်များ (CanvasLayer UI)
   └─ virtual_joystick.gd → Virtual Joystick (Control._draw ဖြင့် ဆွဲသည် — class_name မသုံး)
```

---

## ၈။ Greybox block အဓိကဇယား (main.tscn)

Inspector မှာ တိုက်ရိုက်ပြင်နိုင်ပါတယ်။ `position` = တုံးရဲ့အလယ်ဗဟို (m)၊ `size` = အရွယ်အစား (m)။

| Node အမည် | size (w×h×d) | position (x,y,z) | ရည်ရွယ်ချက် |
|---|---|---|---|
| Floor | 8.4 × 0.2 × 6.4 | 0, -0.1, 0 | ကြမ်းပြင် (ထု 0.2m) |
| WallBack | 8.4 × 3 × 0.2 | 0, 1.5, -3.1 | နောက်နံရံ |
| WallLeft / WallRight | 0.2 × 3 × 6.4 | -4.1 / +4.1, 1.5, 0 | ဘယ်/ညာ နံရံ |
| WallFrontLeft | 6.1 × 3 × 0.2 | -1.15, 1.5, 3.1 | ရှေ့နံရံ (တံခါးဘယ်ဘက်) |
| WallFrontRight | 1.1 × 3 × 0.2 | 3.65, 1.5, 3.1 | ရှေ့နံရံ (တံခါးညာဘက်) |
| WallFrontHeader | 1.2 × 0.8 × 0.2 | 2.5, 2.6, 3.1 | တံခါးအပေါ်ပိုင်း (ဝင်ပေါက် = 1.2w × 2.2h) |
| CounterBody | 0.7 × 1.0 × 2.6 | -2.6, 0.5, 0.2 | POS ကောင်တာခန္ဓာကိုယ် |
| CounterTop | 0.9 × 0.08 × 2.8 | -2.6, 1.04, 0.2 | ကောင်တာအပေါ်ယံ (မျက်နှာပြင် y=1.08) |
| PosMachine (base) | 0.35 × 0.06 × 0.28 | -2.6, 1.11, 1.25 | POS စက် base (Phase 6) |
| PosScreen / PosScreenFace | 0.30×0.22×0.04 / 0.26×0.19×0.012 | -2.6, 1.25, 1.22/1.245 | POS မျက်နှာပြင် + ဖန်သား (Phase 6) |
| PosKeypad | 0.28 × 0.03 × 0.16 | -2.6, 1.095, 1.36 | POS keypad (Phase 6) |
| CashTray | 0.5 × 0.12 × 0.4 | -2.6, 1.14, 0.7 | ငွေသားသတင်းထား (static — ကောက်မရ) |
| MenuBoard | 1.8 × 0.7 × 0.06 | -1.0, 2.2, 2.95 | နံရံပေါ် Menu Board |
| KitchenCounter | 3.6 × 0.9 × 0.8 | -1.0, 0.45, -2.5 | မီးဖိုချောင် ကောင်တာ |
| Stove | 0.9 × 0.9 × 0.8 | 1.4, 0.45, -2.5 | မီးဖို |
| StoveStation/PotBody | 0.5 × 0.2 × 0.5 | 1.4, 1.06, -2.5 | ဒယ်အိုး (ချက်ပြုတ် Station — stove.gd) |
| Fridge | 0.8 × 2.0 × 0.8 | 2.9, 1.0, -2.5 | ရေခဲသိမ်း |
| WallShelf | 3.6 × 0.06 × 0.4 | -1.0, 2.0, -2.75 | နံရံစင် |
| DoorPath | 2.4 × 0.2 × 3.0 | 2.5, -0.1, 4.6 | တံခါးရှေ့ လမ်းကြောင်း (Phase 4 navmesh ချိတ်ဆက်မှု) |
| Table1–3 (Top/Pole/Base/Cloth) | Top 0.9×0.06×0.9 | (-1.5,-0.6) (0.2,-0.6) (-0.3,1.6) | စားပွဲ ၃ ခု + tablecloth (အပေါ်ယံ y=0.76) |
| Chair1–6 (Seat/Back/Leg/Cushion) | Seat 0.42×0.05×0.42 | စားပွဲတစ်ခုလျှင် ၂ ခု | ကုလားထိုင် ၆ ခု + cushion (အထိုင်အမြင့် 0.45m) |

> Phase 6 အပို အလှဆင်များ — `FridgeHandle`, မီးဖို `KnobL/KnobR`, ဒယ်အိုး `PotRim/PotHandleL/R` (MeshInstance3D), စင်ပေါ် `Bottle1–3` — အားလုံး **collision မပါ** (မြင်ကွင်းအလှဆင်သက်သက် — navmesh/physics မထိခိုက်)။

## ၈-ချ။ Pickable ပစ္စည်းများ ချထားရာနေရာ

| Instance | Scene | နေရာ (x, y, z) | တပ်ထားရာ |
|---|---|---|---|
| ItemPlate1–3 | item_plate.tscn | (-1.5, 0.80, -0.6) / (0.2, 0.80, -0.6) / (-0.3, 0.80, 1.6) | Table 1/2/3 |
| ItemCup1–3 | item_cup.tscn | (-1.72, 0.84, -0.82) / (0.42, 0.84, -0.82) / (-0.52, 0.84, 1.38) | Table 1/2/3 |
| ItemBowl1–2 | item_bowl.tscn | (-1.26, 0.83, -0.36) / (-0.05, 0.83, 1.84) | Table 1/3 |
| ItemTray1 | item_tray.tscn | (-2.6, 1.13, -0.3) | POS ကောင်တာ |
| ItemMeat | item_meat.tscn | (-0.3, 1.01, -2.5) | KitchenTop (မီးဖိုဘေး) |

> ပစ္စည်းတိုင်းက **RigidBody3D** ဖြစ်ပြီး PhysicsMaterial (friction 1.0) ပါသည် — ချလိုက်လျှင် ဆွဲငင်အားနဲ့ ကျရောက်၊ စားပွဲ/ကောင်တာ/ကြမ်းပြင်ပေါ် တည်ငြိမ်စွာ နေမည်။ ပစ္စည်း scene တစ်ခုချင်းစီမှာ `item_name` (export variable) ကို Inspector မှ ပြောင်းနိုင်သည်။

---

## ၈-ဇ။ Exterior City (Phase 6 တတိယပိုင်း) — ဆိုင်အပြင် မြို့ပြ layout

ဆိုင်ရှေ့နံရံ (z 3.1) မှ စပြီး z အလိုက် အစိတ်အပိုင်း ခွဲထားသည် — အားလုံး `City` node (Node3D) အောက်မှာရှိသည်။

| အစိတ်အပိုင်း | Node | နေရာ (center) / အရွယ် | မှတ်ချက် |
|---|---|---|---|
| ဆိုင်ရှေ့ ပလက်ဖောင်း | `SidewalkShop` | (0, -0.1, 4.3) / 26 × 0.2 × 2.6 | top y = 0 — collision ပါ |
| ကားလမ်း | `Road` | (0, -0.1, 8.6) / 26 × 0.18 × 6.0 | top y = -0.01 (၁ စင်တီမှတ် နိမ့်) |
| လမ်းလယ် အဖြူကြောင်း | `RoadDash0–7` | x -10.8 + 3.0n / z 8.6 | MeshInstance3D — **collision မပါ** |
| မျက်နှာချင်း ပလက်ဖောင်း | `SidewalkFar` | (0, -0.1, 12.8) / 26 × 0.2 × 2.4 | collision ပါ |
| တိုက် A (အနှိမ့် 7m) | `BldgA` | (-7, 3.5, 16) / 10 × 7 × 4 | collision ပါ — ပြတင်းပေါက် 12 / တံငါ့ အနီ / ဝင်ပေါက် |
| တိုက် B (အနှိမ့် 6m) | `BldgB` | (6.5, 3, 16) / 10 × 6 × 4 | collision ပါ — ပြတင်းပေါက် 8 / တံငါ့ အစိမ်း / ဝင်ပေါက် |
| ဓာတ်တိုင်များ | `StreetLamps/…` | (-8.5, 5.3), (6.5, 5.3), (-5.5, 12.0), (8.0, 12.0) | CSGCylinder3D pole (r 0.09, h 3.6) + Arm/Head/Bulb (emission) |
| သစ်ပင်များ | `Trees/…` | (±11.5, 4.0), (-10.5/-5.5/9.5, 12.7) | ပေါင် CSGCylinder (collision ပါ) + ရွက်ပင် CSGSphere ×2 (**collision မပါ**) |

> **ဖုန်း FPS အတွက် စည်းမျဉ်း** — အပြင်ဘက် အားလုံး static (Shadow မပါ)၊ အလှဆင်များ (ပြတင်းပေါက်/တံငါ့/ရွက်ပင်/RoadDash) **collision မပါ**၊ OmniLight အသစ် **မထည့်** (နေရောင် တစ်လုံးတည်း)၊ CSG segment များ လျှော့ထား (radial_segments 10 / rings 6)။ တိုင်းတာရလဒ် — City ပါ frame = draw calls **+205** / primitives **+98k** / FPS **−4.9%** (software renderer ပေါ် — စက်တိုင်း GPU ပေါ် ပိုသေးမည်)။

> **ဖောက်သည် လမ်းကြောင်း (navmesh ချဲ့ခြင်း)** — `customer_manager.gd` ထဲ grid နယ်နိမိတ် `NAV_MIN_X/MAX_X = ±13m` — spawn နေရာ ၃ ခု (တံခါးရှေ့ + ပလက်ဖောင်းအစွန်း ±9)၊ ဖောက်သည်က `home_spot` မှတ်သားပြီး ထွက်ချိန် ကိုယ့်နေရာသို့ ပြန်လမ်းလျှောက်သည် (`exit_target()`)။ ကားလမ်းပေါ် မသွားနိုင်စေရန် spawn များ ပလက်ဖောင်းပေါ်သာ ထားသည်။

---

## ၈-ည။ Story Mode (ဇတ်လမ်း အဆင့် ၁-၃) — ဆိုင်ဝယ် → ပစ္စည်းဝယ် → ဆိုင်ဖွင့်

ဂိမ်းကို ဇတ်လမ်းအဖြစ် စတင်သည် — Player က **အလုပ်ထွက်ပြီး စုထားသော ငွေ 10,000 ks** ဖြင့် လမ်းမပေါ်မှ စတင်ပါသည်။ `StoryManager` (story.gd) node က အဆင့်များကို စီမံသည်။

| အဆင့် | အခြေအနေ | လုပ်ဆောင်ရမည် |
|---|---|---|
| ၁ | လမ်းမပေါ် စတင် — ဆိုင်ရှေ့ **FOR SALE ဆိုင်းဘုတ်** (5,000 ks) / တံခါးပိတ် | ဆိုင်းဘုတ်ကို ချိန်ပြီး **E / Grab** နှိပ် → ငွေ 5,000 ks ကျန် + တံခါးအလိုအလျောက် ဖွင့် |
| ၂ | ဆိုင်ထဲ **ဗလာကျင်း** (ပရိဘောဂ မရှိ) — **SHOP ခလုတ်** ပေါ်လာ | Panel ထဲမှ မီးဖို+ဒယ်အိုး (1,500) / စားပွဲ+ကုလားထိုင် စုံ (1,000) / အသားစိမ်းဗန်း (500) ဝယ် → **2,000 ks ကျန်** |
| ၃ | တံခါးဘေး **CLOSED ဆိုင်းဘုတ်** (အနီ) | ဆိုင်းဘုတ်ကို နှိပ် → **OPEN** (အစိမ်း) → ၂ စက္ကန့်အတွင်း ပထမ ဖောက်သည် လမ်းမမှ ဝင်လာ |
| ၄ | ဆိုင်ဖွင့်ပြီး — လုပ်ငန်းအရှိန် | SHOP panel ထဲ **Upgrade** (Table +1 ×3 / Fast Stove / Marketing) + **အလှဆင်** (Menu Board 250 / Hanging Lamps 200 / Flower Pot 150) ခလုတ်များ ပေါ်လာ |

**အလုပ်လုပ်ပုံ (သင်ယူရန်)** —
- ပရိဘောဂများကို scene ထဲ ကြိုတည်ဆောက်ပြီး `visible=false + use_collision=false` ဖြင့် ဖျောက်ထားသည် (`story.gd` → `_set_node()`) — ဝယ်မှ ပြန်ဖွင့်ပြီး navmesh ပြန်တည်ဆောက်သည် (ဖောက်သည် လမ်းကြောင်း မှန်ရန်)။ RigidBody (အသား/ပန်းကန်) များကို `freeze + collision_layer=0` ဖြင့် ပိတ်သည်။
- ဆိုင်းဘုတ် interact — player.gd က RayCast hit node ကို `story.story_target()` ဖြင့် စစ်ပြီး `story_hint_text()` / `interact()` ကို ခေါ်သည် (duck-typing ပုံစံ)။
- **မြန်မာ UI font** — `assets/fonts/NotoSansMyanmar-Regular.ttf` (OFL license) + Latin အတွက် DejaVu Sans fallback — objective စာသား / FOR SALE ဆိုင်းဘုတ် / CLOSED-OPEN / ဖောက်သည် bubble ("အသားကင် ၁ ပွဲ!") များမှာ ပေါ်သည် (`ui_font.gd` helper)။
- Table +1 upgrade — ပထမ ၂ ကြိမ်မှာ ဖျောက်ထားသော **Table2 → Table3 စုံများ** ပြန်ဖွင့်သည် (ပန်းကန်/ခွက်များ အတူ) — ၃ ကြိမ်မြောက်မှသာ Table4 runtime spawn (အရင်စနစ်)။
- အသားဗန်း (meat_kit) ကို မီးဖို မဝယ်ခင် ဝယ်လျှင် `meat_pending` ထားပြီး မီးဖိုဝယ်မှ ကြမ်းပြင်ပေါ် မကျစေဘဲ KitchenTop ပေါ် ပေါ်လာသည်။

**3D Model (GLB) ထည့်သွင်းခြင်း** — `assets/models/` ထဲမှာ တံခါး ၃ + ခုံ ၁ + **ဆိုင် kit ၁၂** model (glTF 2.0) —
| Model | အသုံးပြုမှု | နေရာ |
|---|---|---|
| `doorway.glb` | ဆိုင်တံခါး (frame + door leaf — wood) | `Shop/DoorPivot/DoorModel` — scale (2.47, 2.18, 2.2) = gap 1.2×2.2m |
| `doorwayFront.glb` | တိုက်ခန်း A — glass door | `City/DoorModelA` — scale (2.06, 2.18, 2.2) + yaw 180° |
| `doorwayOpen.glb` | တိုက်ခန်း B — open frame (leaf မပါ) | `City/DoorModelB` — အတူ |
| `chairCushion.glb` | **ကုလားထိုင် ၈ ခုလုံး** (သစ်သား ladder-back + နီ cushion) | `Shop/Chair1-6_Model` (tscn) + `Chair7/8_Model` (Table4 runtime — story.gd `_add_chair_model()`) — scale 2.07 = 0.41×0.95m |
| `wall.glb` | **Phase 7 — နံရံ panel ×8** (back ×3, front ×1, side ×4) | `Shop/WP_*` — scale (2.47, 2.18, 2.2), sx per-run ချိန်ညှိ |
| `wallHalf.glb` | နံရံဝက် (front တံခါးဘေး) | `Shop/WP_Front2` |
| `wallDoorway.glb` | တံခါးပွင့်ပါ နံရံ (hole 0.486×1.010 = doorway.glb အတိအကျ) | `Shop/WP_FrontDoor` origin x 1.265 → hole x 1.9..3.1 |
| `wallWindow.glb` | **ဘယ်နံရံ ဝင်းဒိုး** (glass BLEND — sill 0.748) | `Shop/WP_LeftWin` yaw 90 |
| `wallWindowSlide.glb` | **ညာနံရံ slide ဝင်းဒိုး** (pane ၂ ချက်) | `Shop/WP_RightWin` yaw −90 (Table4 အပေါ်) |
| `floorFull.glb` | **ကြမ်းပြင် tile 2×2m × 12** | `Shop/FloorT_00..23` — y −0.045 (top +5mm — z-fight ရှောင်) |
| `kitchenStove.glb` | **Phase 8 — မီးဖို** (wood body + white cooktop + burner ၄ ခု + knob ၅ လုံး + glass oven door) | `Shop/Stove_Model` — scale (2.093, 2.0, 1.778), pos (0.95, 0, −2.1) = CSG Stove footprint အတိအကျ |
| `wallCorner/wallCornerRond/floorCorner/floorCornerRound/floorHalf.glb` | စစ်ဆေးပြီး — **stepped corner ဒီဇိုင်း** (z-run arm 0.5 offset) ကြောင့် flush ထောင့်နှင့် မကိုက် — ဆိုင်ထဲ မသုံး (သိမ်းထား) | `assets/models/` |

- Godot 4 က `.glb` ကို **အလိုအလျောက် import** လုပ်သည် (`godot --import` → `.godot/imported/*.scn`) — tscn ထဲ `instance=ExtResource()` ဖြင့် ထည့်သည်။
- Model origin က frame လက်ဝဲအဆစ် (bounds x 0..0.486m) — yaw 180° လှည့်လျှင် frame က `[pos.x-1.0 .. pos.x]` ဘက် တွားသွားသည် (အတည်ပြု — `debug_model_pos.gd`)။
- **ခုံ model** — origin က ခြေအနား (footprint corner) — wrap Node3D (ခုံအလယ် + yaw) + child local offset (-0.207, 0, 0.207) ဖြင့် footprint အလယ် ညှိသည် (rotation က offset ကို အလိုအလျောက် လှည့်ပေး)။ Model က +z ဘက် ရှေ့ဆောင်သဖြင့် CSG convention (back at +z) နှင့် ပြောင်းပြန် — yaw + π လှည့်သည်။ CSG chair parts (Seat/Back/Leg/Cushion) `visible=false` + collision ဆက်ရှိသည်။
- **တံခါး swing** — model ရဲ့ `door` child node ကို hinge ပေါ် လှည့်သည် (story.gd `_open_door()` — -1.85 rad tween 0.8s)။ CSG Door slab ကို `visible=false + use_collision=true` ဖြင့် **collision အတွက်သာ** ထားသည် — ဖျောက်ထားသော CSG ကို physics/navmesh က ဆက်မြင်သည်။
- greybox အစားထိုးမှု — City DoorA/DoorB boxes `visible=false` (collision မပါသော deco များ)။

**Phase 7 — ဆိုင် rebuild (GLB wall kit)** — CSG နံရံ/ကြမ်းပြင် များကို `visible=false` (collision အတွက်သာ — door/chair နည်းတူ) + GLB panel/tile များ ပြသည် —
- **Panel scale (2.47, 2.18, 2.2)** = တံခါးစံ — panel 2.47×2.81m၊ wallDoorway hole 1.2×2.2m = ရှိပြီးသား တံခါး model အတိအကျ ဝင်။
- **ထောင့်များ** — panel runs များ outer face အထိ တိုး၍ ထပ်တွေ့ (perpendicular interpenetration — coplanar မဟုတ်သဖြင့် z-fight မရှိ)။ Kit ၏ `wallCorner*` pieces များက stepped corner (arm body x 0.5..0.55 — z-run wall ကို 0.5 စတက်ဖ် ဖယ်ထား) အတွက်သာ ဒီဇိုင်းဖြစ်သဖြင့် flush ထောင့်တွင် မသုံးပါ။
- **မျက်နှာကြက် 2.81m** သို့ လျှော့ (panel top 1.29×2.18 = 2.812 နှင့် တစ်သာတည်း)။
- **GLB fix** — `wall.glb`/`wallHalf.glb` တွင် box ၃ ခု (wood/_defaultMat/metalDark) တစ်နေရာတည်း stack ဖြစ်နေသဖြင့် (z-fight + facing မတူညီ) — build script က copy ပြီးပြီး `_defaultMat` single prim + `doubleSided: true` ဖြင့် ပြင်သည် (`GLB_FIX:` log ကြည့်)။
- စစ်ဆေးမှု — `check_scene.gd` phase 1: WP_Back1/WP_FrontDoor/WP_LeftWin/WP_RightWin/FloorT_00 visible + WallBack CSG collision-only; ceiling y 2.91 test update။

**Phase 8 — မီးဖို GLB (kitchenStove)** — CSG Stove အစား GLB model ပြသည် —
- **Stove CSG** = `visible=false + use_collision=true` (collision-only — story က မထိတော့ပါ)။ **StovePanel/KnobL/KnobR** = GLB ထဲ cooktop+knob ပါပြီးသဖြင့် လုံးဝ ဖျောက် (collision မပါ)။
- **Story** — `Stove_Model` က stove_kit ဝယ်မှ ပေါ် (phase 1-3 ဖျောက် — `_set_node` Node3D branch)။ PotBody/PotRim/handles များ ဆက် hidden-list ထဲ။
- **Pot ချိန်ညှိ** — GLB grate top 0.87-0.88 (model 0.435-0.44 × sy 2.0) — pot cluster 0.08m ချ: PotBody 1.06→0.98, PotRim 1.17→1.09, handles 1.12→1.04, Slot 1.19→1.11, CookArea 1.32→1.24, ProgressBG 1.5→1.42 — pot က grate ပေါ် ကပ်တည်း။
- **GLB structure ကောင်းမွန်** — position accessor တစ်ခု မျှဝေ + index sets ၄ ခု (metal/wood/metalDark/carpetWhite) = complementary parts (z-fight မရှိ — wall.glb stack bug နှင့် မတူ)။
- စစ်ဆေးမှု — phase 1: Stove CSG collision-only + Stove_Model hidden; ချက်ပြုတ် section: Stove_Model visible; collision CSG count 27→28; pot-grab raycast aim −0.41 (pot ချမှုနှင့် လိုက်အောင်)။

**Phase 9 — Procedural textures (flat color → texture များ)** — PIL + numpy ဖြင့် ဖန်တီး (`scripts/gen_shop_textures.py`) —
- **floor_wood.png** (512²) — သစ်ပြား ၄ ပြား/tile (0.5m) + အမွေးကြောင်း + အဆစ် — **floorFull.glb** ထဲ inject (mat 0, white factor, matte)။
- **wall_plaster.png** (256²) — အင်္ဂတေ (blob mottle + အစင့်) — **wall.glb/wallHalf.glb** fix ပြီးပြီး inject + **uv_mult 0.0254** (KitBash UVs span ±39 units — စံချိန်ညှိမလုပ်ရင် blob-dot pattern ဖြစ်သည်)။
- **counter_walnut.png** (512²) — သစ်ညို grain — CSG `m_kitchen` (KitchenCounter + WallShelf) — tscn ext Texture2D + albedo white + uv1_scale (3,1,1)။
- injector — `scripts/inject_glb_texture.py` (PNG → bufferView/image/sampler/texture + material.baseColorTexture; uv_mult = TEXCOORD_0 ပြန်စီး)။ Godot က floorFull ၏ embedded PNG ကို `floorFull_0.png` အဖြစ် extract လုပ်သည် (normal)။
- Cost သုည — draw calls တူ + texture ၃ ခု (ZIP 1.0MB)။ SCENE_CHECK PASS / FPS 9.4 / stutter cv 0.00 မပြောင်း။

**Phase 9 fix — နံရံ gap + အစင်းကြောင်း (user report)** —
- **Front-right gap 0.19m** — `wallHalf` model x 0..0.5 (**တဝက်**) ကို sx 0.375 နဲ့ ထားလို့ အကျယ် 0.1875 ဘဲ — ထောင့်မှာ ကောင်းကင်/မြို့ပြ ယိုစိမ့် (အဖြူ ဒလြောက်)။ **fix: sx 0.75** (0.5 × 0.75 = 0.375m အတိအကျ)။
- **Plaster အစင်းကြောင်း** — texture ရဲ့ low-freq blob pattern (၆-၉ ခု) က wall UV repeat ပေါ် ကြီးမားသော diagonal bands ဖြစ်စေ — **blob ဖယ်** (fine speckle သာ ကျန်)။
- **ထောင့် step များ** — front/back band (x −4.11..4.11) က left/right band inner face (±4.0) ကို 0.11m ကျော် — နေရောင်ကျရာ ထောင့်တွင် အလင်း stripe — **fix: WP_Left1 origin z 3.0→3.11 + sx 1.875 / WP_Right2 sx 0.995→1.105 / WP_Right1 origin z −3.0→−3.11 + sx 2.645 / WP_Left2 sx 1.765→1.875** (band ၄ ခုစလုံး ±3.11 အထိ — ထောင့် cell ၄ ခု ဖုံး)။
- **Window pane စစ်ဆေး** — wallWindowSlide body က x 0..1 စွန်းအထိ solid ✓ (pane ၂ ချက် x 0..0.375 local — slide-open ဒီဇိုင်း — open ကြောင့် အပြင် မြင်ရသည် = intended)။ Frame protrusion (z −0.0696) ရဲ့ side face က joint မှာ နေရောင်စက် — panel joint သဘာဝ။
- **Shadow** — Sun `shadow_bias 0.15 / shadow_normal_bias 3.0 / shadow_blur 2.0` (acne + စတော့ edge နူးညံ့)။
- စစ်ဆေး — 4-angle shots (`scripts/debug_wall_shots.gd`) — gap/bands/steps အားလုံး ပျောက်၊ SCENE_CHECK PASS / FPS 9.2 / stutter cv 0.01။

**Phase 9 test — Z-fighting + Shadow artifacts (user report စစ်ဆေး)** —
- **Z-fight micro-jitter test** (`scripts/debug_zfight.gd` + `analyze_zfight.py`) — view ၆ ခု (floor tile seams / wall joint x 1.37 / ceiling-wall junction / front exterior / city sidewalk / side exterior) တွင် ကင်မရာ 3mm jitter နှစ်ကြိမ် render → per-pixel diff (>24) → **erosion 2×** (edge parallax ဖယ်) — ရလဒ် **flat-surface interior changes = 0 px အားလုံး** (raw diff 670-1602px = edge parallax သာ — test sensitivity အတည်)။ **Z-fighting မရှိ** — floor tiles +5mm design offset ✓ / hidden CSG walls render မဝင် ✓ / panel joints perpendicular (coplanar မဟုတ်) ✓ / city boxes internal faces ✓။
- **Shadow artifacts** — exterior ground (building/lamp shadow soft edge ✓), interior floor sun patch (legit beam ✓), exterior sunlit wall (gradient ရှင်း ✓), door front (blown-out bright သာ — acne မဟုတ်) — **acne stripes / peter-panning / shadow leak မတွေ့** (bias 0.15 / normal_bias 3.0 / blur 2.0 သင့်တော်)။
- နိဂုံး — နံရံ/ကြမ်းပြင်/မျက်နှာကြက်/မြို့ပြ တွင် Z-fighting မရှိ + Shadow artifact မရှိ — ပြင်ဆင်ရန် မလို။

**Phase 10 — Supply Shop UI (user request)** — Shop Icon နှိပ် → လေးထောင့် panel (gold border) ပွင့်သည် —
- **Shop Icon** — ဘယ်အပေါ် cart ပုံ (56px) — အဆင့် ၂ (ဆိုင်ဝယ်ပြီး) မှ ပေါ်သည်။ နှိပ် → panel ဖွင့်/ပိတ်။
- **Panel** — Back icon (◀ ပြန်) + ခေါင်းစဉ် + ငွေ label + Tab ၆ ခု (icon + text) + item cards + Cart bar + Toast။
- **Tab များ** — အစားအသောက် (burger) / အအေး (ခွက်) / ထုပ်ပိုး (ဘူး) / ကိရိယာ (ကြော်ပန်း) / ပရိဘောဂ (ခုံ) / အဆင့်မြှင့် (arrow) — **active tab လိမ္မော်ရောင် highlight**။
- **ကုန်ပစ္စည်း ၂၁ မျိုး** — user ညွှန်း (အသားပြား/ပေါင်မုန့်/ဆလတ်/ချိစ်/အာလူး၊ ကိုလာ/ရေသန့်/ကော်ဖီ/ရေခဲ၊ ဘာဂါဘူး/ခွက်/ပိုက်/တစ်ရှူး၊ ကင်စက်/ကြော်စက်/ရေခဲသေတ္တာ/ငွေရှင်းကောင်တာ၊ စားပွဲ/ခုံ/မီးဆိုင်း/ဆိုင်းဘုတ်) — card များ အရောင် swatch + မြန်မာနာမည် + စျေးနှုန်း + **−/qty/+**။
- **Cart/Checkout** — ရွေးစုံ → "အော်ဒါတင် ✓" တစ်ချက်နှိပ် — ငွေနှုတ် (မလုံလောက်လျှင် toast သတိပေး) + **တံခါးဘေး Delivery pile** သို့ spawn (အသား→item_meat / အအေး→item_cup GLB — ကျန် placeholder ဘောက်စီ + Label3D မြန်မာနာမည် — model အသစ် ပို့လာလျှင် ITEMS.scene path ထည့်ရုံ)။
- **အဆင့်မြှင့် tab** — Phase 5 kit/upgrade ခလုတ် ၉ ခု ရွှေ့ထား (phase visibility အတိအကျ — Stove/Table/Meat kit အဆင့် ၂၊ upgrade/အလှဆင် အဆင့် ၄)။
- Fonts — Noto Sans Myanmar အားလုံး; responsive (panel ၈၆%×၉၀% clamp, grid 3/2 columns)। Icons — `scripts/gen_shop_icons.py` (PIL 8 ခု → assets/ui)။
- စမ်းသပ် — SCENE_CHECK=PASS (panel ဖွင့် / tab switch / cart 1300 / order ငွေနှုတ် / props 3 spawn / cart ရှင်း) + FPS 9.4 / stutter cv 0.00 မပြောင်း။

**Phase 10b — စားစရာ GLB ၆ ခု (user upload — burger/cake/hot-dog/pizza/turkey/wholer-ham)** —
- **Item scenes ၆ ခု** (item_burger/cake/hotdog/pizza/turkey/ham.tscn) — RigidBody3D (pickable.gd — GLB multi-mesh highlight support) + GLB Model (scale 0.35-0.5 — စားပွဲပေါ် အနှီးအမှန် size) + BoxShape3D collision။
- **Shop food tab** — ဘာဂါ 800 / ကိတ်မုန့် 1,200 / ဟော့ဒေါက် 700 / ပီဇာ 1,500 / အင်ဒီးငှက်ကင် 2,000 / ဝက်ပေါင်သား 1,800 — ဝယ်ပြီး တံခါးဘေး Delivery pile သို့ spawn (ကောက်ယူ/ချ လုပ်နိုင်)။
- **pickable.gd upgrade** — "$Mesh" child မရှိလျှင် (GLB) အတွင်း MeshInstance3D အားလုံး ရှာ၍ highlight/restoration လုပ်သည် (ArrayMesh "material" property မရှိခြင်း bug fix ပါ)။
- **အရောင် ဖြေရှင်းချက် (နောက်ဆုံး — user colormap.png ဖြင့်)** — GLB များက Textures/colormap.png (external) ကို ခေါ်သည်; upload PNG အစေားပိုင်းများက palette မဟုတ် (preview render များ)။ နောက်ပို့လာသော **colormap.png (512×512, 252 colors)** က 6 model လုံး၏ shared palette atlas — UV point စစ်ဆေးမှုအရ burger bun/salad/tomato + hotdog sausage + pizza herbs + cake အရောင်များ တိုက်ဆိုင်မှန်ကန် (0 black)။ Inject — **flip=False** (Godot သည် stored image ကို top-left တိုက်ရိုက် sample) + **NEAREST sampler** (palette cell နယ်နိမိတ် မရောစေရန်) — 6 model လုံး စာအလှမှန်ကန်သော အရောင် (cake အနီအစက် / pizza အဆာပလုံး / ham bone tip ပါ)။
- မှတ်ချက် — အရင် COLOR_0 vertex-color approximation (`fix_food_colors.py`) ကို colormap.png ရောက်ပြီးနောက် အစားထိုးပြီး (script က backup အဖြစ် ကျန်)။
- စမ်းသပ် — SCENE_CHECK=PASS (cart 2100 / props 4 / ဘာဂါ GLB Pickable+Model instance ✓) + solo render ၆ ခုလုံး အရောင်မှန် + FPS 9.7 / stutter မပြောင်း။

---

## ၉။ ကိုယ်တိုင်စမ်းကြည့်ရန် လေ့ကျင့်ခန်းများ

1. **ဖုန်းမှာ စမ်း** — Godot editor မှာ Project → Export → Android template ထည့်ပြီး APK ထုတ်ကာ ဖုန်းမှာ install လုပ်ကြည့်ပါ (Export templates — https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html)။ Touchscreen UI တွေ အလိုအလျောက် ပေါ်လာမည်။
2. **Touch look အားချိန်** — `player.gd` ထဲ `TOUCH_LOOK_SENSITIVITY` ကို 0.004 → 0.008 (မြန်လာ) / 0.002 (ဖြည်းလာ) ပြောင်းကြည့်ပါ။
3. **Joystick အရွယ်ချိန်** — `virtual_joystick.gd` ထဲ `max_radius` / `base_radius` / `knob_radius` တန်ဖိုးများ ကြီးစေ/သေးစေ ပြောင်းကြည့်ပါ။
4. **Sprint ခလုတ် ထပ်ထည့်** — `btn_jump.png` ကို အခြေခံပြီး `btn_sprint.png` ဆောက် → JumpSlot ပုံစံအတိုင်း SprintSlot + SprintButton (action = "sprint") ထည့်ပါ။
5. **ပစ္စည်းအသစ် ထည့်** — `item_cup.tscn` ကို duplicate လုပ်ပြီး `item_spoon.tscn` (Mesh size 0.03×0.02×0.15, item_name = "Spoon") ဆောက်ကာ main.tscn ထဲ ချပါ။
6. **ကိုင်နေရာရွှေ့ / ပစ်အားချိန် / highlight အရောင်** — `HoldPoint` position၊ `TOSS_VELOCITY`၊ `HIGHLIGHT_EMISSION` တို့ကို ပြောင်းကြည့်ပါ။
7. **Joystick နေရာရွှေ့** — Joystick Control ရဲ့ anchors (0, 0.5)-(0.45, 1) ကို ပြောင်းပြီး zone ကျယ်စေ/ကိုယ်တိုင်ကြိုက်တဲ့နေရာ ချကြည့်ပါ (`_layout()` ရဲ့ Vector2(0.3, 0.5) က စက်ဝိုင်းဗဟို အချိုး)။
8. **ချက်ပြုတ် အချိန်ချိန်** — `item_meat.tscn` ထဲ `cook_time` / `burn_time` ကို 1–2 စက္ကန့် လျှော့ပြီး ချက်/ပွားတဲ့ အရှိန် ကြည့်ပါ။
9. **ချက်နိုင်သော ပစ္စည်းအသစ်** — `item_meat.tscn` ကို duplicate လုပ်ပြီး `item_dough.tscn` (item_name = "Dough", အရောင် အဝါဖျော့) ဆောက်ကာ main.tscn ထဲ ချပါ — cookable.gd ကိုပဲ ချိတ်ရလို့ ဒယ်အိုးထဲ ချက်လို့ရသည် (COLOR_RAW / COLOR_COOKED များ အလိုက် ချိန်ပါ)။
10. **ဖောက်သည် အရေအတွက် / အချိန် ချိန်** — `customer_manager.gd` ၏ `spawn_interval` (8 → 4 ဖြည်းဖြည်း လျှော့) / `max_customers` (2 → 4) နှင့် `customer.gd` ၏ `order_wait` / `eat_time` / `move_speed` ကို ပြောင်းကြည့်ပါ (Inspector export များ)။
11. **အော်ဒါ Bubble ပြောင်း** — `customer.gd` ၏ `_start_ordering()` ထဲ bubble text ("1x Cooked Meat!") ကို မိမိ menu အတိုင်း ပြောင်းပြီး `modulate` အရောင်လည်း ပြောင်းကြည့်ပါ။
12. **စားရန်နေရာ ထပ်ထည့်** — `customer_manager.gd` ၏ `eat_spots` array ထဲ စားပွဲဘေး နေရာ အသစ် ထပ်ထည့်ပြီး `max_customers` ကို တိုးကာ ဖောက်သည်များ နေရာ ခွဲဝေပုံ ကြည့်ပါ။
13. **Upgrade စျေးနှုန်း / ငွေ ချိန်** — `economy.gd` ၏ `PRICES` (စျေးများ) နှင့် `money` (စတင်ငွေ)၊ `customer.gd` ၏ `meal_price` (စားပွဲတစ်ပွဲတန်ဖိုး) ကို ပြောင်းကာ ဂိမ်းစီးပွားရေး အရှိန် ချိန်ကြည့်ပါ။
14. **Upgrade အသစ် ထည့်** — "Music" upgrade ထပ်ထည့်ကြည့်ပါ — `economy.gd` PRICES ထဲ `{"music": 200}` ထည့် → manager ၏ `_on_upgrade_bought()` match branch ထည့် (ဥပမာ — AudioStreamPlayer3D ဖွင့်) → `main.tscn` ShopUI/UpgradePanel ထဲ ခလုတ် node ထပ်ဆောက် → shop_hud.gd မှာ ချိတ်ဆက်ပါ။
15. **အချောထည် ပစ္စည်း အသွေးပြောင်း** — `ITEM_MODELS` ထဲ ကြိုက်ရာ ပစ္စည်း၏ `parts` ထဲ အပိုင်းအသစ် ထပ်ထည့်ကြည့်ပါ (ဥပမာ — ပန်းကန်ပေါ် ဟင်းသီးဟင်းရွက် အစိမ်းလေး) — collision မပါရလျှင် လုံခြုံသည်။ ဖောက်သည် `customer.tscn` ထဲ ဦးထုပ် (BoxMesh) ကဲ့သို့ အပိုင်း ထပ်ထည့်ပြီး Visual hierarchy အလုပ်လုပ်ပုံ လေ့လာပါ။

---

## ၁၀။ နောက် Phase များ (Roadmap)

| Phase | အကြောင်းအရာ | သင်ယူရမည့် အဓိကအချက် |
|---|---|---|
| Phase 3 ✅ | **ချက်ပြုတ် စနစ် (ဒယ်အိုး + အသားစိမ်း → အသားကျက်)** | **Timer, State Machine, Area3D, duck-typing** — ပြီးပါပြီ |
| Phase 4 ✅ | **Customer AI (ဖောက်သည် ဝင်/အော်ဒါမှာ/စား/ထွက် + Serve)** | **NavigationRegion3D, NavigationAgent3D, procedural navmesh, collision layers** — ပြီးပါပြီ |
| Phase 5 ✅ | **Economy & Upgrades (ငွေရှင်း + စားပွဲ/မီးဖို/Marketing ခလုတ်များ)** | **Signals, singleton-style state, static var, runtime CSG spawn, UI buttons** — ပြီးပါပြီ |
| Phase 6 ✅ (ပထမပိုင်း) | **Interior Assets (အချောထည် 3D Model များ + ဖောက်သည် humanoid + ထိုင်ခြင်း)** | **Primitive meshes, multi-part models, Decor pattern, duck-typed mesh, Tween, pivots** — ပြီးပါပြီ |
| Phase 6 ✅ (ဒုတိယပိုင်း) | **Interior Lighting (မျက်နှာကြက် + မီးဆိုင်း) + ဖုန်း hint ပြင်ဆင်ချက်** | **OmniLight3D, emission materials, ambient light, shadow performance, device-conditional UI, TouchUI hint phrasing** — ပြီးပါပြီ |
| Phase 6 ✅ (ထစ်မှု ပြင်ဆင်ချက်) | **ဖုန်း ထစ်မှု (stutter) ဖြေရှင်းချက်** | **3D physics interpolation, physics-time yaw accumulator, tween interpolation OFF/reset, project.godot parser rule (comment မထည့်ရ), mobile shadow atlas** — ပြီးပါပြီ |
| Phase 6 ✅ (တတိယပိုင်း) | **Exterior City (ဆိုင်အပြင် မြို့ပြမြင်ကွင်း — ပလက်ဖောင်း/လမ်း/တိုက်ခန်း/ဓာတ်တိုင်/သစ်ပင် + spawn လမ်းကြောင်း ချဲ့ခြင်း)** | **CSGCylinder3D/CSGSphere3D primitives, collision-free decoration, navmesh grid ချဲ့ခြင်း, multi spawn spots, draw-call budget** — ပြီးပါပြီ |
| v48 ✅ | **NYC City Kit (ဆိုင်အပြင် မြို့ပြ အချောထည် — buildings/props/vehicles — merged GLB)** | **glTF pipeline (COLOR_0 bake + q16 quantize + place/merge), draw-call budget (205→77), invisible collision proxies, kit license** — ပြီးပါပြီ |
| v49 ✅ | **City Blueprint Layout (64×70 — လမ်း ၂ သွယ် + B1–B4 + Parking Lot ၂ ခု + Entrance Path + props ၄၀ + skyline)** | **PLACEMENTS rearrange, CSG grounds 9 ခု, stall divider mesh, CK_ proxies 34→59, SCENE_CHECK=PASS** — ပြီးပါပြီ |
| Story ✅ (အဆင့် ၁-၃) | **ဇတ်လမ်း — ဆိုင်ဝယ် (FOR SALE 5,000) → ဗလာဆိုင် ပစ္စည်းဝယ် (SHOP panel) → CLOSED→OPEN ဆိုင်ဖွင့် + မြန်မာ UI font** | **State machine phases, visible/collision toggle + navmesh rebuild, interact duck-typing, FontFile fallback, RigidBody freeze gating** — ပြီးပါပြီ |
| Story 📋 (အဆင့် ၄-၆) | **လုပ်ငန်းတိုးချဲ့ / မီနူးအသစ် (Recipes) / Helper AI ဝန်ထမ်းများ** | **Unlock system, new cookable items, employee AI** — နောက်အဆင့်များ |
| Phase 7 | Order system + inventory (ကျက်ပြီးပစ္စည်း ပေးရန်) | Signals, inventory |
| Phase 8 | NPC ခြေလှုပ်လှုပ် (AnimationPlayer) + အသံ + Save system | AnimationPlayer, AudioStreamPlayer3D, Resource saving |

---

## ၁၁။ အသုံးဝင် စာရွက်စာတမ်းများ (တရားဝင် Godot Docs)

- Godot download — https://godotengine.org/download
- Your first 3D game (FPS အခြေခံ tutorial) — https://docs.godotengine.org/en/stable/getting_started/first_3d_game/index.html
- CharacterBody3D class reference — https://docs.godotengine.org/en/stable/classes/class_characterbody3d.html
- RigidBody3D class reference — https://docs.godotengine.org/en/stable/classes/class_rigidbody3d.html
- RayCast3D class reference — https://docs.godotengine.org/en/stable/classes/class_raycast3d.html
- TouchScreenButton class reference — https://docs.godotengine.org/en/stable/classes/class_touchscreenbutton.html
- Exporting for Android — https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html
- CSGBox3D class reference — https://docs.godotengine.org/en/stable/classes/class_csgbox3d.html
- NavigationRegion3D class reference — https://docs.godotengine.org/en/stable/classes/class_navigationregion3d.html
- NavigationAgent3D class reference — https://docs.godotengine.org/en/stable/classes/class_navigationagent3d.html
- Using NavigationServer3D (navmesh အလုပ်လုပ်ပုံ) — https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_introduction_3d.html
- 3D tutorials index — https://docs.godotengine.org/en/stable/tutorials/3d/index.html

## ၁၂။ Shop စားစရာ Tab Icon များ (user preview PNG)

- Shop Icon → အစားအသောက် Tab မှာ item card တစ်ခုချင်းစီမှာ **စားစရာ icon အစစ်** ပြသည် (အရင်က အရောင် swatch အရိုးရိုး)။
- Source — user upload preview PNG 9 ခု (burger/cake/hot-dog/pizza/fries/wholer-ham/sandwich/skewer-vegetables/skewer) + turkey ကို 3D model render (green bg → chroma-key)။
- Process — preview PNG များသည် alpha=0 bg ပြီးသား → autocrop → square pad → 96×96 NEAREST (`scripts/make_food_icons.py`) → `assets/ui/icon_<id>.png` 10 ခု။
- Mapping — meat←skewer / bread←sandwich / lettuce←skewer-vegetables / fries / burger / cake / hotdog / pizza / turkey←3D render / ham←wholer-ham။ **ချိစ် (cheese)** မှာ source image မရှိလို့ color swatch fallback (နောက် cheese PNG ပို့လာလျှင် `assets/ui/icon_cheese.png` ထည့်ရုံနဲ့ အလိုအလျောက် ပြပါမည်)။
- shop_hud.gd — `_build_item_card()` icon ရှိလျှင် TextureRect (40×40 keep-aspect) / မရှိလျှင် အရောင် swatch။ Order flow (cart total / buy) ပြောင်းလဲမှုမရှိ။

## ၁၃။ Story Part 2 — တံခါး/ရေခဲသေတ္တာ/အသားစိမ်/ကော်ဖီစက် (user cup.glb + plate.glb)

**ဇတ်လမ်း အပိုင်း ၁ flow** — Player (10,000 ks) → FOR SALE ဆိုင်းဘုတ် ဝယ် (5,000) → **တံခါး အပိတ်** → Player ကိုယ်တိုင် E နှိပ်ပြီး တံခါး ဖွင့် → အထဲ ဗလာ (5,000 ks ကျန်) → SHOP က ပစ္စည်း/စားစရာ ဝယ် → အသားများ **ရေခဲသေတ္တာထဲ အလိုအလျောက် သိမ်း** → CLOSED/OPEN ဆိုင်းဘုတ် → မီးဖို လေ့ကျင့်ချက် (အသားစိမ် → ကင် → ပန်းကန်) + ကော်ဖီဖျော် → **အသားကင်ပန်းကန်စုံ + ကော်ဖီ** = အသုံးပြုလို့ရသော အစားသောက် combo။

- **(1) တံခါး** — ဆိုင်ဝယ်ပြီးလျှင် တံခါး အပိတ် (user story)။ Player က Crosshair ချိန်ပြီး E → တံခါး ဖွင့်/ပိတ် (tween 0.8s + အသံ door.wav)။ tween race fix — အလျင်လှည့်လျှင် အရင် tween kill + callback မှာ ပိတ်နေဆဲလျှင်သာ collision ပြန်ဖွင့်။
- **(2) ရေခဲသေတ္တာ** — greybox အစား CSG hollow shell (union − subtraction — ရှေ့ဖွင့်) + တံခါး (E → လှည့် + အသံ fridge.wav) + အတွင်းမီး (InsideLight — ဖွင့်လျှင် လင်း) + အထပ် ၂ ခု + slots ၄ ခု။ E နှိပ် — ဖွင့်/ပိတ်။ လက်ထဲပစ္စည်း + E ရေခဲသေတ္တာပေါ် → သိမ်း။ အတွင်းပစ္စည်း E → တိုက်ရိုက် ကောက်။
- **(3) အသားစိမ် system** — Shop က ham/turkey ဝယ်လျှင် fridge ထဲ **raw tint** (ပန်းရောင် — GLB surface material × Color(1.0, 0.5, 0.65)) အဖြစ် အလိုအလျောက် သိမ်း (fridge ပြည့်လျှင် pile ကျ)။ မီးဖိုတင် + ကင်လျှင် tint ဖယ် — **မူလ (ကင်ပြီးသား) အရောင် ပြန်** (cookable_glb.gd — Cookable state machine + GLB tint)။ ဆက်ကင်လျှင် မီးပွား tint။
- **Coffee Machine** — မီးဖိုချောင် ကောင်တာပေါ် (CSG + နီ button)။ ခွက်ကိုင် + E → ခွက် tray ပေါ် ချ + **၃ စက္ကန့် ဖျော်ခြင်း** (pour.wav ကော်ဖီကျသံ) → ခွက်ထဲ ကော်ဖီအညိုရောင် အရည် (CoffeeFill mesh) → "ကော်ဖီ" (Coffee Cup Ready)။
- **ပန်းကန် combo** — plate.glb (KitchenTop ပေါ် ServePlate + စားပွဲများပေါ် plates အားလုံး) — ကျက်ပြီး အသား + E ပန်းကန်ပေါ် → "အသားကင်ပန်းကန်စုံ" (အသား ပန်းကန် child — အတူ သယ်)။ ဖောက်သည်က **ပန်းကန်စုံ လက်ခံ** (is_served duck-typing)။
- **Models** — cup.glb (ခွက်အလွတ် — ကော်ဖီစက်နား ၂ ခု + စားပွဲများ) / plate.glb — colormap.png inject (flip=False + NEAREST)။ Sounds — procedural WAV (pour 3.2s / door 0.6s / fridge 0.4s) → assets/sounds/။
- Scripts — fridge.gd / coffee_machine.gd / cup_item.gd / plate_station.gd / cookable_glb.gd (အသစ် ၅ ခု) + story.gd (door/fridge routing) + supply.gd (receiver → fridge) + shop_hud.gd (raw flag) + customer.gd (plate combo လက်ခံ)။

## ၁၄။ Fix Round 3 — တံခါး exact rebuild / fridge GLB / textures

- **တံခါး (exact fit)** — doorway GLB အစား CSG exact rebuild: hole (x 1.9..3.1 × y 0..2.2) နဲ့ **အတိအကျ ကပ်** — leaf (1.16×2.12 walnut texture) + jamb ၃ ခု (frame) + မှန် window + handle ၂ ခု။ **အဖွင့် = အတွင်းဘက်** (+1.9 rad — leaf ဆိုင်ထဲ ရောက်သွား) / **အပိတ် = 0.35s EASE_IN နာနာ ပိတ်** + door.wav။ ပိတ်လျှင် collision ဖြတ်မရ၊ ဖွင့်လျှင် လွတ်။ tween race fix (kill + guard callback)။ **DoorSign OPEN/CLOSED နဲ့ မဆက်စပ်တော့** — တံခါး = Player ကိုယ်တိုင် E နှိပ်။
- **FOR SALE sign** — ဝယ်ပြီး sign node ဖျောက်ရုံသာ မဟုတ် — **Board/Post collision ပါ ပိတ်** (မမြင်ရသော ဆိုင်းဘုတ် နံရံ မကျန်တော့)။
- **ရေခဲသေတ္တာ = kitchenFridge.glb** (user upload 4 ခုကနေ ရွေး — doorFridge/doorFreezer real door nodes + interior shelves ပါ) scale 2.2 → 0.95w × 2.02h။ E နှိပ် → **GLB တံခါးနှစ်ခု အတိအကျ လှည့်/ပြန်ပိတ်** (tween → 0.0 exact) + အတွင်းမီး + fridge.wav။ အတွင်း slots 4 — **အသားစိမ် raw tint မြင်တွေ့ရ** (ham/turkey) + collision ဖြတ်မရ။
- **ကြမ်းပြင်** — floor tiles y −0.045 → −0.04 (top margin 1cm — ခုန်စဉ် texture တုန်ခါမှု လျှော့)။
- **Textures** — ကော်ဖီစက် = procedural **steel_brushed.png** (brushed metal 256² — m_mach metallic 0.45) + တံခါး leaf/jambs = counter_walnut.png (m_door) + မှန် window (m_glass)။
- check_scene — door pivot +1.9 inward swing check + sign collision check + counts update (boxes 116)။ FPS 9.6 (city view)။

## ၁၅။ Fix Round 4 — တံခါး window/handle bug + နံရံထောင့် အလင်းပေါက်

- **တံခါး window/handle position bug (အဓိက fix)** — Story Part 3 မှာ window/handle child positions ကို pivot-space နဲ့ ရေးမိ (leaf center-relative ဖြစ်ရမည်) → window/handle တွေ လေထဲ လွင့်နေခဲ့သည် (user မြင်ခဲ့တဲ့ "ဖွင့်စဉ် ပုံစံမှားယွင်း")။ ယခု leaf center-relative အတိအကျ + **window နှစ်ဘက်စလုံး** (ရှေ့/အနောက် — ဖွင့်စဉ် ပြန်ဘက်မှာလည်း မှန်မြင်ရ) + **handle ကြီး (steel)** ✓
- **တံခါး ပိတ်စဉ် Player ကာကွယ်** — player တံခါးပွင့်ထဲ (x 1.62..3.38, z 2.55..3.5) ရှိနေလျှင် ပိတ်လို့ မပေး (hint "နေရာလွတ်မှ တံခါး ပိတ်နိုင်ပါတယ်" 1.6s) — leaf အတွင်း player မနှပ်စေရ ✓
- **ဖွင့်ပြီး leaf = collision ON** — ဖွင့်ထားသော တံခါး panel ကိုလည်း ဖြတ်သွားမရ (tween callback `_door_tween_opened`) ✓
- **နံရံထောင့်/တွဲဆက် အလင်းပေါက်** — GLB panel joints (x 1.265, 3.735) + ထောင့် 4 ခု — solid CSG filler များ (inset 5mm — coplanar z-fight ရှောင်) — အလင်း hairline ပေါက်မှု ပျောက် ✓
- **Lamp shadow ×4** — LampDining/Kitchen/Counter/East အားလုံး shadow ON (နံရံဖောက် အလင်းပေါက် ရပ် — FPS 9.7 မထိခိုက်) + fridge InsideLight range 0.9 (fridge အတွင်းသာ) ✓
- check_scene — shadow lights 4 မျှော်မှန်း + boxes 124 + ဖွင့်ပြီး leaf collision ON check ✓

## ၁၆။ Story Part 5 — ဆိုင်ပုံစံပြောင်း — ရှေ့မျက်နှာပြင် display window

- **ဘေးနံရံ window ၂ ခု ဖယ်ရှား** — WP_LeftWin (wallWindow) / WP_RightWin (wallWindowSlide) → **plain wall panel အစာထိုး** (WP_LeftMid / WP_RightMid — span အတိအကျ အတိုင်း) ✓
- **ရှေ့မျက်နှာပြင် display window ၂ ခု** — door ဘယ်ဘက် segment မှာ shopfront စတိုင် စီစဉ်: wall 0.21 | **win1 1.6 (x -3.9..-2.3)** | wall 1.4 | **win2 1.6 (x -0.9..0.7)** | wall 0.565 → window-window-door အလှအချိုး ✓
- window joints အသစ် ၄ ခု (x -3.9 / -2.3 / -0.9 / 0.7) — **JointF3..F6 fillers** (inset — အလင်းပေါက် ရှောင်) ✓
- window reveal (အတွင်းမှာ မီးခိုရောင်) = wallWindow GLB kit ရဲ့ပုံမှန် design (အရင်ဘေး window အတိုင်း)
- check_scene — boxes 128 + WP_FrontWin1/2 + WP_LeftMid/RightMid checks ✓ / FPS 8.9 (draws 954)

## ၁၇။ Fix Round 6 — နံရံ/ကြမ်းပြင် seam dots + corner sun wedge

- **ကြမ်းပြင် 5cm ကွက်လပ်** — FloorT tiles ±4.0/±3.0 အထိဘဲ / panel မျက်နှစ် ±4.05/±3.05 → နံရံတဝိုက် အဖြူ wedge → **perimeter strip tiles 4 ခု** (FloorT_W/E/N/S — 0.11m × full length) + **skirting board 5 Seg** (walnut — ထောင့်အထိ) ✓
- **Joint fillers panel ထူထဲ** — GLB panel ထူ 5.5cm (3.05..3.11) — fillers အတွင်းသာ (3.055..3.105) + back/left/right joints အားလုံး + **m_wall beige** (panel အရောင်တူ — အဖြူ အစက် မပေါ်) ✓
- **နေရောင်ခြည် wedge (back-left corner)** — အဓိကအကြောင်းရင်းခံ ၂ ခု — (1) GLB panel meshes cast_shadow ပိတ် (wall kit asset) → **WP_ panels အားလုံး cast_shadow ON + two-sided material** (story._ready) (2) ceiling rim grazing bleed → **Roof slab** (footprint ထက် 0.5m ထွက်) + **OccBL occluder** (panel volume ထဲ beam path ပိတ်) ✓
- **Lamp shadow acne** — shadow_bias 0.3 + normal_bias 2.5 ✓ / Sun — bias 0.12 + normal_bias 1.0 + max_distance 40 ✓
- check_scene — boxes 145 + collidable 29 + shadow lights 4 ✓ / FPS 8.4

## ၁၈။ Layout 2.0 — နမူနာပုံအတိုင်း စားသောက်ဆိုင် zone အပြည့်အစုံ

- **ပုံစံ** — နမူနာပုံ (design document) အတိုင်း — Counter & Prep Zone / Professional Kitchen / 2-tops & 4-tops Dining / Outdoor seating + ကျောက်စရစ် ဥယျာဉ် / ဖန်သားပြင် + walkway
- **Zone divider** — x −1.6 partition pilaster (h 2.2 — counter/prep zone | kitchen ခြား — pick spots အားလုံး ဖွင့်)
- **Glass display case** — ငွေရှင်းကောင်တာ ရှေ့ဘက် L-ပုံစံ (walnut base + glass + top)
- **2-top စားပွဲ ၂ ခု + GLB ကုလားထိုင် ၄ ခု** — dining အရှေ့ဘက် (Table5/Table6 + ChairN1-4)
- **အပြင်ဘက်** — porch စားပွဲ ၂ ခု + ကုလားထိုင် ၄ ခု (ChairO1-4) + **ကျောက်စရစ် strip ၂ ခု + အပင် ၆ ပင်** (ဝင်ပေါက် နှစ်ဘက်)
- **သိုလှောင်ခန်း** — Cupboard + ShelfW2 (အနောက်အနောက်တောင်ထောင့်)
- Gameplay anchors (KitchenTop/MEAT_SPOT, Stove, Fridge, CashDesk, Table1-3 spots) မပြောင်း — customer flow မပျက်
- check_scene — boxes 200 / collidable 82 ✓

## ၁၉။ Layout 2.0 Step 2 — Kitchen Elevation + Communal + Awning

- **Range hood** — မီးဖိုအပေါ် hood body + chimney (m_steel — Kitchen Elevation ပုံအတိုင်း)
- **East shelf + အိုးအငယ် ၃ လုံး** — stove/oven အပေါ် စင်္ကaphan (PotS1-3 — MeshInstance3D)
- **Communal ရှည်စားပွဲ** (1.3m — CommTop/LegW/LegE တ (1.55, −0.6)) + **ခုံတောင်း ၄ ခု** (Stool1-4 — seat CSG collision + leg MeshInstance3D)
- **ဝင်ပေါက် awning** — အနီကြိုးစပ် တံငါ့ (AwningShop — m_awnA — collision မရှိ)
- Gameplay-safe နေရာချထားမှု — drop-test corridor (x 2.4..2.7) + cook stand spot (1.4, −1.35) ကင်း / pick raycasts အားလုံး ဖွင့်
- check_scene — boxes 204 / collidable 85 ✓ / **FPS 7.8** (အသစ် များ ~100 draws ကြောင့် 8.0 ကနေ အနည်းငယ်ကျ)

## ၂၀။ Shop 12×10 — အခန်း ၄ ခန်း rebuild (ပုံအသစ်အတိုင်း)

- **ဆိုင်အရွယ်** — 8×6 → **12×10m** (x −6..6, z −7..3 — ရှေ့နံရံ/တံခါး/ပလက်ဖောင်း မပြောင်း)
- **အခန်းဖွဲ့** — Dining 7×6 (x −6..1) | Counter&Hallway 3×6 (x 1..4 — ဝင်ပေါက် + POS + serving counter) | Kitchen 6×4 (x 0..6, z −7..−3) | Prep&Storage 4×4 (x −6..−2) | Corridor 2×4
- **အခန်းခွဲနံရံ** — h 2.81 partition walls + doorways (Dining↔Hallway 1.6m / Corridor→Kitchen 1.0m / Corridor→Prep 1.0m) + **serving counter** (ဟင်းထုတ်ကောင်တာ x 1.5..3.5)
- **Shell** — Floor/Walls/Ceiling/Roof 12×10 + GLB panel bands ပြန်စီ (Back 5 / Front +2 / Left 5 / Right 5) + floor tiles 6×5
- **ပစ္စည်း ပြန်သုံး** — Kitchen set (counter/stove/hood/shelf/coffee) → Kitchen အသစ် | Fridge+Cupboard+Shelf → Prep&Storage | POS counter+display case+MenuBoard → Hallway | Table5/6+communal+stools → Dining | Table1-4 + customer spots မပြောင်း
- **ပစ္စည်း ဖျောက်ထား (မဖျက်)** — PartZone / ShelfE / PotS1-3 (hidden — ပြန်ဖွင့်လိုရ)
- **Gameplay** — MEAT_SPOT → (1.2, 1.01, −6.6) / StoveStation → (4.35, −6.6) / Fridge → (−4.5, −6.36) / Table4 runtime → (−4.5, 0.9) / Lamps 6 (Prep/Corr အသစ်)
- **Bug fixes** — ItemMeat initial position / ChairN3-player overlap / check look_at aiming (ကြမ်းပြင် slide ကြောင့်)
- check_scene — boxes 215 / collidable 94 / omnis 7 / shadow 6 ✓ / **FPS 7.7** (နေရာ 2 ဆ)

## ၂၁။ Layout 3.0 — "Open Kitchen + Service Bar" (ဆန်းသစ် redesign)

- **စိတ်ကူး** — ပုံဟောင်း (အခန်းပိတ် ၄ ခန်း + Corridor) စနစ် ဖယ်ရှင်း — ခေတ်စားသော **open-plan** ဆိုင်ပုံစံသို့ ပြောင်း (ဖောက်သည်မှန်းချက် ချက်ပုံစား)
- **အခန်းဖွဲ့ (အသစ်)** — Open Dining Hall (တောင်ဘက် ကျယ်ဝန်း) | Open Kitchen (မြောက် — မီးဖိုချောင် ဖော်ပြမှု) | **Prep & Storage room (အနောက်မြောက် — အခန်းပိတ်တစ်ခုတည်း)**
- **ဖယ်ရှင်း** — အခန်းခွဲနံရံ ၉ ခု (WallA-D) + ServingCtr/Top — ပစ္စည်းဟောင်း မဖျက် (PartZone/ShelfE ဖျောက်ထားမြဲ)
- **Prep room (NW)** — အရှေ့နံရံ x −2 (တံခါး z −5.3..−4.3 — မီးဖိုချောင်ဘက်မှ ဝင်) + တောင်နံရံ z −3 — ရေခဲသေတ္တာ/Cupboard/ShelfW2 အတိအကျ
- **Service Bar** — BarBase/BarTop (x 1.6..5.2, z −2.5) + **bar stool ၃ ခု** (StoolB1-3 — အမြင့် 0.66) + staff ဝင်ပေါက် x 5.2..6 — communal စားပွဲနှင့် တန်းညှိ
- **အလှအပ** — မျက်နှာကြက် တုံး ၃ ခု (Beam1-3) + နံရံပန်းချီ ၂ ချပ် (Art1/Art2) + LampBar pendant
- **Bug fix** — MEAT_SPOT (−0.75, −2.5) floating → KitchenTop (0.8, 1.01, −6.6)
- **Gameplay** — MEAT/Stove/Fridge/Table1-4/Customer စနစ်များ မပြောင်း — check_scene look_at aiming (box 214 / collision 93)
- check_scene **PASS** ✓ / FPS **7.1** (beams/bar ပွားလို့ 7.7→7.1)

## ၂၂။ ဆိုင်အတွင်း စစ်ဆေးရေး (Audit) — တွေ့ရှိချက် + ပြင်ဆင်ပြီးများ + Priority အစီအစဉ်

### စစ်ဆေးမှု ၃ မျိုး (ဂိမ်း Run ဖြင့်)
1. **Physics probe** — item ၁၃ ခု linear_velocity + နေရာ (အားလုံး ရပ်တည် ✓)
2. **Walkability sweep** — နေရာ ၁၈ ခု teleport (၁၆ ✓ / ၂ ခု drift — အကြောင်းရင်းခံ တွေ့)
3. **Geometry audit** — တံခါးလမ်းကြောင်း vs ပစ္စည်း + မျက်စိဖြင့် လည်ပတ်စစ်ဆေးခြင်း (ရှုခင်း ၁၁ ချက်)

### တွေ့ရှိပြီး ပြင်ဆင်ပြီး (၄ ချက် — check PASS ✓)
| # | ပြဿနာ | အတည်ပြု | Fix |
|---|---|---|---|
| A1 | **MenuBoard** တံခါးပေါ် အနိမ့်လွန်း — player ခေါင်းထိ (push) | drift 0.189 @ (2.5, 2.9) | y 2.2 → **2.45** |
| A2 | **Display case** တံခါးဝင်လမ်းပိတ် (overlap 0.95m) | geometry + t1 shot | x 2.65 → **5.5** (အရှေ့နံရံ) |
| A3 | **ItemTray1** နေရာဟောင်း (POS ရွှေ့ပြီး) — ကြမ်းပြင်ပေါ် ကျနေ | probe y 0.039 | → **(2.2, 1.14, −0.6)** ကောင်တာပေါ် |
| A4 | **MEAT_SPOT** (0.8) ≠ instance (1.2) — မတူညီ | grep | const → **1.2** |

### Bug မဟုတ် (စစ်ရင်း သိရှိ)
- မီးဖိုချောင် ပစ္စည်း "မမြင်ရ" = `STORY_HIDDEN["stove_kit"]` — ဝယ်မှ ပေါ် (စနစ်မှန်)
- MenuBoard "မမြင်ရ" = `STORY_DECO["deco_menu"]` — ဝယ်မှ ပေါ် (စနစ်မှန်)
- Money: shop 5,000 / table_kit 1,000 — HUD နဲ့ တူညီ ✓

### ကျန်ရှိ Priority အစီအစဉ် (user ရွေးချယ်ရန်)
- **P1 — ကစားလို့ သေချာစေ (polish)**: POS screen ကို ဖောက်သည်ဘက် (east) လှည့် / ကော်ဖီစက် ကွပ်ခဲနေရာ → ကောင်တာအနောက်ဘက် / display case အနီး မီးထပ်
- **P2 — အခန်း ဖြည့်စွဲ**: Prep room (အသင့်ပြင်စားပွဲ + ရေစပျophobic sink) / Service Bar ပေါ် ဟင်းထုတ်ပစ္စည်း / dining နံရံ အလှထပ်
- **P3 — စနစ်ထပ်**: နေ့စဉ် open/close စနစ် (HUD CLOSED banner ရှိပြီးသား) / ဖောက်သည် စောင့်ဆိုင်း + review / ဆိုင်ချဲ့ထွန်း

## ၂၃။ Layout Resize Geometry Audit — အလယ်ထဲ ဒေါက်တိုင်/ကန့်လန့်တုံး ပြဿနာ (user report fix)

### အကြောင်းရင်း (user diagnosis မှန် — Hardcoded Coordinates)
ဆိုင်ကို 8×6 → 12×10 ချဲ့သောအခါ အရွယ်ဟောင်း အထောက်အထား (±4.05, ±3.05) ဖြင့်
emit ထားသော nodes များ နံရံအသစ် (±6.1, −7.1/3.1) အတွင်း လွတ်နေခြင်း —
Non-Uniform Scaling မဟုတ် (parent scale မရှိ) — Position Offset အမှန်။

### ဖျက်/ရွှေ့လိုက်သော nodes (14 ဖျက် + 3 ရွှေ့ + Beam ဖြန့်)
| Node | အရွယ်ဟောင်းနေရာ | ပြင်ဆင် |
|---|---|---|
| PostFR/FL/BR/BL (walnut ထောင့်တိုင်) | (±4.03, ±3.02) — အခန်းထဲ ရပ်နေ | **ဖျက်** |
| CornerFillFR/FL/BR/BL | (±4.055, ±3.055) — အခန်းထဲ | **ဖျက်** |
| JointB1/B2 (နောက်နံရံဟောင်း joints) | z −3.08 — မီးဖိုချောင်ထဲ လွင့် | **ဖျက်** |
| JointL1/L2 (ဘယ်နံရံဟောင်း) | x −4.08 — dining ထဲ လွင့် | **ဖျက်** |
| JointR1/R2 (ညာနံရံဟောင်း) | x 4.08 — hall ထဲ လွင့် | **ဖျက်** |
| SK_Back/Left/Right (skirting) | z −3.04 / x ±4.04 — ကြမ်းပြင်ပေါ် ကန့်လန့်လိုင်း | နံရံအသစ်သို့ **ရွှေ့** (z −6.93 / x ±5.93, အလျား 10.2-12.2m) |
| Beam1/2/3 (မျက်နှာကြက်တန်း) | z 0/1/2 — ရှေ့ပိုင်း စုနေ | **z −4.6/−1.8/1.9** ဖြန့် (pendant lamps −5.0/−2.5/1.3 မထိအောင်) |

JointF1-6 (ရှေ့နံရံ) ချန် — panel အသစ် seams နှင့် ကိုက်ညီပြီးသား။
PartZone က visible=false (ဖျောက်ပြီးသား)။

### စိစစ်အတည်ပြုချက်
- tscn တွင် ဖျက်ရာ nodes ကျန်ရှိ = **0** ✓ / SK_Back z −6.93 ✓ / Beam1 z −4.6 ✓
- check_scene မျှော်မှန်း box count **214 → 200** (14 ဖျက်လိုက်သည်နှင့် ညီ) — **SCENE_CHECK=PASS** ✓
- user screenshots မြင်ကွင်း ၃ ချက် (ကသျှင်း/dining-east/dining-west) ပြန်ရိုက် — **တိုင်အားလုံး ပျောက် ✓**

## ၂၄။ Z-Fighting / Light Bleeding Fix — နံရံထောင့်/ဆုံစပ် အဖြူစင်များ (user report fix)

### အကြောင်းရင်း (user diagnosis မှန် — Gap Sparkles / Light Bleeding)
နံရံ CSG များ (WallBack/Left/Right) visible=false — GLB panel များက visual ဖြစ်သော်လည်း
panel seam အက်ကြောင်းများ/ထောင့် slit များမှ အပြင်ဘက် (ကောင်းကင်အဖြူ) တိုက်ရိုက်ပေါက် —
ထို့ပြင် skirting နောက်ကွာ 5mm gap နှင့် PrepWallE1 မျက်နှာ coplanar တို့ပါဝင်။
(UV/Texture bleeding မဟုတ် — ဂီဩမေထရီအက်ကြောင်းသက်သက်။)

### ဖြေရှင်းချက်
| Fix | အသေးစိတ် |
|---|---|
| **Inner wall skin 3 ခု** (visible m_wall, collision မပါ) | Panel များ နောက်ကွာ ပြတ်ကြောင်းအားလုံး ဖုံး — Back (12.4×3.05×0.1 @ z −7.06) / Left / Right (@ x ∓6.07) — skin face သည် panel back face နောက် 1cm (double-sided mesh နှင့် coplanar z-fight ရှောင်ရန် — ပထမ −7.05 တွင် stripe moiré ဖြစ်ခဲ့သဖြင့် 2cm ဆုတ်) |
| **Skirting bite-fix** | ထူ 0.02 → 0.04 — နောက်မျက်နှာ panel mesh အတွင်း 2cm နစ် (gap လည်းမဟုတ် coplanar လည်းမဟုတ်) — SK_Back z −6.95 / SK_Left/Right x ±5.95 / SK_Front z 3.05 |
| **PrepWallE1** | မြောက်မျက်နှာ −7.0 → −7.05 (skin face နှင့် coplanar မဖြစ်ရန်) |

### စိစစ်အတည်ပြုချက်
- check_scene box count **200 → 203** (skin 3) — collision 93 (skins NO_COLLISION) — **SCENE_CHECK=PASS** ✓
- ထောင့်/ကြမ်းခိုင်/ကြမ်းပြင် ဆုံစပ် မြင်ကွင်း ၃ ချက် ပြန်ရိုက် — **အဖြူစင် + moiré အားလုံး ပျောက် ✓**

## ၂၅။ Shadow Acne / Sawtooth Aliasing Fix — DirectionalLight3D Shadow Quality (user report fix)

### ရှာဖွေမှု (user analysis မှန်)
- **ပထမပုံ (နံရံ-တိုင် ကြား "gap")**: ဂီဩမေထရီ audit အရ နံရာအနီး tall pillar node **မရှိ** —
  sawtooth (အထစ်ထစ်) အစွန်းသည် ဂီဩမေထရီ gap လက်ခဏာ **မဟုတ်** (gap ဆို ဖြောင့်မျဉ်းဖြစ်မည်) —
  **alias ဖြစ်နေသော shadow boundary** ဖြစ်သည် (sunlit နံရံနှင့် အရိပ်နယ်နိမိတ် ကြား jagged edge)။
- **ဒုတိယပုံ (မြေပြင်အရိပ်စွန်း)**: DirectionalLight3D shadow map aliasing — texel အကြမ်း။
- Sun: single split (mode 2) @ 45m range + 2048 atlas → texel **2.2cm** — aliasing အဓိကအကြောင်း။

### Shadow Tune
| Setting | အရင် | အသစ် | အကျိုး |
|---|---|---|---|
| shadow_bias | 0.12 | **0.18** | acne လျှော့ |
| shadow_normal_bias | 1.0 | **1.5** | grazing wall acne လျှော့ (3.0 က peter-panning ဖြစ်ခဲ့) |
| shadow_blur | 2.0 | **2.5** | sawtooth edge နူးညံ့ |
| directional_shadow_max_distance | 45 | **32** | texel 2.2 → **1.6cm** (မြို့ကွက် 40m အတွင်း အလုံအလောက်) |
| directional_shadow/soft_shadow_filter_quality | default | **3** (mobile အပါ) | PCF smooth |
| positional_shadow/soft_shadow_filter_quality | default | **2** (mobile အပါ) | မီးထွန်းအရိပ် နူးညံ့ |

### စိစစ်အတည်ပြုချက်
- **SCENE_CHECK=PASS** ✓ / ZIP integrity OK
- အပြင် ထောင့်ဆုံ + မြေပြင်အရိပ် မြင်ကွင်း ၂ ချက် ပြန်ရိုက် — **အရိပ်စွန်း နူးညံ့ / sawtooth မမြင်ရ** ✓
- Geometry gap မရှိ (နံရံ/panel/skin အားလုံး ကပ်လျက်) — နောက်ထပ် patch မလို ✓

## ၂၆။ Orphan / Leftover Wall Piece Audit — user တောင်းဆိုတဲ့ စစ်ဆေးမှု ၃ ချက် (ရလဒ် — မတွေ့ / Clean)

### (၁) Scene Tree orphan audit (orphan_audit.py — tscn node အားလုံး parse)
- **Exact duplicate meshes**: မရှိ (StreetLamp×4/Tree×5 ရဲ့ local coords တူခြင်း = parent ကွဲ — world မထပ်)
- **နံရံ shell zones** (x ±5.9..6.6, z −7.35..−6.85 / 2.85..3.35) ထဲ ဝင်နေသော mesh —
  KitchenCounter/Cupboard/Art1-2/Hood/PrepWallE1 စသည် = **layout အသစ်ရဲ့ legit furniture/wall** အားလုံး
- **Old-layout coords (±4.x/±3.x) နား tall-thin piece**: PrepWallS (prep room နံရံ — လက်ရှိ layout),
  JambL/R + JointF1-6 (တံခါး/ရှေ့ panel seams — လက်ရှိ) — **8×6-era orphan ကျန်မနေ** (Post/CornerFill/
  JointB-L-R ၂၃ ပိုင်းမှာ ဖျက်ပြီး)
- **visible=false inventory**: နံရံ CSG (collision-only) + chair/pre-built များ = story unhide စနစ် — intentional

### (၂) Runtime spawn logic (double-spawn check)
- story.gd ထဲ **add_child = 0** — buy_item = state flag + pre-built node unhide သာ
- runtime instantiate များ = customer/meat/chair-model (customer seat) — **queue_free နှင့် ရှင်းသည်**
- နံရံ/trim ကို runtime မှာ ဆောက်တာ **လုံးဝမရှိ** → double-spawn ဖြစ်လို့မရ ✓

### (၃) အနီးကပ် close-up မြင်ကွင်း ၄ ချက် (overlap vs crack ခွဲခြား)
c1 အနောက်နံရံ (Art/panel) / c2 နောက်နံရံ junction / c3 ရှေ့နံရံ JointF / c4 ကြမ်းခိုင်ဆုံ —
**ပါးလွှာ ထပ်နေသော မျက်နှာပြင်လည်းမရှိ၊ အက်ကြောင်းလည်းမရှိ** — အဖြူစင် လုံးဝမတွေ့ ✓

### မှတ်ချက်
အရွယ်အစားဟောင်း (8×6) အစိတ်အပိုင်း ကျန်ရှိမှု **မရှိ** — အဖြူစင် ပြဿနာ လက်ရှိမတွေ့။
နေရာအတိအကျနှင့် မြင်ကွင်း screenshot ပြန်ပေးပါက ထိုနေရာကို တိုက်ရိုက် ဆက်စစ်ပါမည်။

## ၂၇။ Mobile Depth Precision Fix — အဖြူ dash lines အတွက် အဓိကအကြောင်းရင်း (user shots 4 ပုံ)

### Diagnosis ဖြစ်စဉ်
- User shots ၄ ပုံ: ထောင့် seam (၂/၃ — floor-to-ceiling dashed line), ကြမ်းခိုင် junction (၄),
  ကြမ်းပြင် junction (၁) တွင် အဖြူ **dashed** စင်များ။
- Desktop တွင် ထိုနေရာအတိအကျ render (corner_hunt.gd) — **clean** → device-specific ပြဿနာ။
- **Root cause**: Camera3D near/far မသတ်မှတ်ရာ Godot default **near 0.05 / far 4000**
  (ratio 80,000) — scene geometry အဝေးဆုံး 17.5m သာရှိသော်လည်း far 4000 ထား —
  **mobile 16-bit depth buffer** တွင် 6-7m အကွာ 1cm-apart faces (panel backs ↔ skins,
  panel seam edges) ကို ခွဲမရ — depth test အလှည့်ကျ နောက်ကျော → **z-fight dashes**
  (dash ဖြစ်ရခြင်း = perspective depth error သည် face တစ်လျှောက် စင်းများအဖြစ် ပြောင်းလျက်)။
  Desktop 24-bit depth ကြောင့် desktop render clean ✓

### Fix
| Setting | အရင် | အသစ် | အကျိုး |
|---|---|---|---|
| Camera near | 0.05 (default) | **0.1** | depth ratio လျှော့ |
| Camera far | 4000 (default) | **60** | ratio 80,000 → **600** — precision **133×** တိုး (7m တွင် ±7.5mm) |
| InnerSkin recess | panel back နောက် 1cm | **2.5cm** | mobile precision margin ခံ့ |

### စိစစ်အတည်ပြုချက်
- **SCENE_CHECK=PASS** ✓ / ZIP integrity OK
- Desktop re-render (ထောင့် ၄ နေရာ) — **regression မရှိ — clean** ✓
- မှတ်ချက် — sandbox တွင် Android GPU မရှိ — ဖုန်းမှာ dash ပျောက်မပျောက် user confirm လုပ်ရမည်။
  (geometry ဘက်မှာ အက်ကြောင်းမရှိ — skins က အားလုံးဖုံးထားပြီးသား — depth precision က ကျန်တဲ့ တစ်ခုတည်းသော ရှင်ပြင်။)

## ၂၈။ "အဖြူစာရွက်ပုံစံ နံရံပိုင်း" Fix — kit model material mismatch + embedded CSG z-fight (user report fix)

### User မေးခွန်း (၃) မျိုးထဲမှာ ဘာလဲ — **အဖြေ: (၂) Z-Fighting + Material Mismatch**
(၁) Light Leaking မဟုတ် / (၃) AA shimmering မဟုတ် — geometry audit + close-up render ဖြင့် အတည်ပြု။

### ရှာဖွေမှု (GLB mesh/material dump ဖြင့် အတည်ပြု)
| ပြဿနာ | အချက်အလက် |
|---|---|
| **"အဖြူ/မီးခိုး စာရွက်ပုံစံ အပိုင်း"** | wallWindow/wallDoorway GLB များထဲရှိ **"metalDark"** surface (albedo 0.59, 0.66, 0.66 — grey-green) — flat panels (wall.glb `_defaultMat` tan texture) နှင့် **အရောင်မတူ** — ဝေးရင် နံရံပေါ် ကပ်ထားသည့် အဖြူစာရွက်လို၊ နီးရင် material ကွဲမြင် |
| **Protruding step** | doorway/window kit မျက်နှာ z **2.956** vs flat panels z **3.0** — အခန်းထဲ 4.4cm ထွက်နေ ("ဖြတ်ပိုင်ထားသလို" depth step) |
| **Z-fight ရင်းမြစ်များ** | JambL/R/T (z 2.975..3.135) = kit frame volume (2.956..3.154) အတွင်း နစ်နေ / JointF1-6 (3.055..3.105) = panel mesh (3.0..3.11) အတွင်း လုံးဝနစ်နေ — နှစ်မျိုးစလုံး မမြင်ရသော်လည်း depth fight ဖြစ် |

### Fix
1. **WP_FrontWin1/Win2/FrontDoor z 3.11 → 3.154** — kit မျက်နှာများ flat panels နှင့် flush (step ပျောက်)
2. **JambL/R/T ဖျက်** — kit ကိုယ့် frame ရှိပြီး (ပြတ်ထွက် double-frame + z-fight ပျောက်)
3. **JointF1-6 ဖျက်** — panel tiling အတိအကျဖြစ်ပြီး မလိုတော့
4. **MenuBoard z 2.95 → 2.97** — back face နံရံနှင့် flush
5. **main.gd `_override_kit_metal()`** — Win1/Win2/Door instances ရှိ metalDark surface များကို m_wall (tan) runtime override — နံရံ တစ်ရောင်တည်း

### စိစစ်အတည်ပြုချက်
- **SCENE_CHECK=PASS** ✓ (box 194 = 203 − Jamb 3 − JointF 6)
- Win2/Door အနီးကပ် render BEFORE/AFTER — **grey-green patch လုံးဝပျောက် — နံရံ uniform tan** ✓
- door/window များ ပုံမှန် frame+glass အဖြစ် မြင်ရ (open/close logic မထိခိုက်) ✓

## ၂၉။ Build Version Tag + Delivery Verification (user "မအောင်မြင်သေး" အတွက် protocol)

### ZIP fix-layer audit (restaurant-sim-godot-phase2.zip / v29.zip အတွက် အတည်ပြုပြီး)
| Fix layer | ရလဒ် |
|---|---|
| Camera near 0.1 / far 60 (depth precision) | player.tscn ✓ |
| InnerSkin ×3 (seam cover) | main.tscn ✓ |
| JambL/R/T + JointF1-6 ဖျက် (z-fight source) | main.tscn ✓ |
| Door/Win GLB flush z 3.154 | main.tscn ✓ |
| metalDark → m_wall override | player.gd ✓ |
| SCENE_CHECK | PASS ✓ (box 194) |

### Build Tag
- ဖုန်း screen အပေါ်-ဘယ် corner မှာ **"BUILD v29 (2026-11-24)"** အသေး ပေါ်နေမည် —
  **သင့်ဖုန်းမှာ ဒီစာလုံး မပေါ်လျှင် = ZIP ဟောင်း ဖြစ်နေဆဲ** (cache/stale install) —
  **restaurant-sim-godot-v29.zip** (နာမည်အသစ်) မှ ပြန်ဒေါင်းလုဒ်လုပ်ပါ။

### Test Protocol (နောက်ထပ် report လုပ်ပါက)
1. v29.zip ဒေါင်းလုဒ် → import → run
2. screen အပေါ်ဘယ်မှာ "BUILD v29" ပေါ်မှန်း screenshot နှင့်အတည်ပြု
3. ပြဿနာ မြင်ရသော နေရာ (တံခါး/window) **နီးကပ် screenshot ၂-၃ ပုံ** ပေးပါ —
   အဖြူပုံစံ အပိုင်းအစက (a) frame ပတ်ပတ်လည်လား (b) နံရံပြားပေါ် patch လား (c) seam စင်းလား —
   ထိုအတိအကျဖြင့် နောက်ဆုံး fix အတည်ပြုနိုင်ပါမည်။

## ၃၀။ Sawtooth Seam Fix — Wall CSG backing + _defaultMat override (user v29 screenshots နောက်)

### User v29 screenshots (5 ပုံ — BUILD v29 tag အတည်ပြု — build မှန်ကန်) ဖြင့် ရှာတွေ့
| အတွားအတသျှင် (sawtooth) | အကြောင်းရင်း |
|---|---|
| Front wall seam တိုင်းမှာ အဖြူ အတွားအတသျှင် | GLB panel seams များမှာ float32 ULP **micro-gap** — **နောက်ကျော geometry မရှိ** (WallFront CSGs hidden) → **sky/env ပေါက်** |
| ထောင့်များ (corner strips 9cm panel မရှိ) | skins (2.5cm နောက်) မြင်ရ — panel/skin junction step |
| Door/window နီးကပ် အဖြူ အပိုင်းအစများ | wallDoorway/wallWindow ၏ **`_defaultMat` = အဖြူ (1,1,1) texture မရှိ** — v29 override က metalDark သာပြင် |

### v30 Fix
1. **WallBack/Left/Right/FrontLeft/FrontRight unhide** + အနည်းငယ် ပြောင်းလဲ — မျက်နှာပြင်များ **panel faces နောက် 12mm** (coplanar မဖြစ်စေရန်) —
   seam micro-gap / corner strip တိုင်းမှာ **tan backing** (tan-vs-tan = မမြင်ရ)
2. **`_override_kit_metal()` ကို ချဲ့** — `["metalDark", "_defaultMat"]` — doorway/window အဖြူ မျက်နှာပြင်များ → m_wall
3. check_scene: WallBack rule အသစ် (visible+collision — seam backing)

### Texture စစ်ဆေးချက် (GLB extract)
- wall.glb tex0 256×256 **တစ်ပြားတည်း** (223,216,204) — texture edge pattern မရှိ ✓
- wallDoorway/wallWindow **images=0** — flat color materials သာ (အဖြူ _defaultMat ကို v30 override)

### စိစစ်အတည်ပြုချက်
- **SCENE_CHECK=PASS** ✓ / seam+corner+door close-up renders — အဖြူ dashes မရှိ ✓

## ၃၁။ Seam Cover Battens + Under-tile backing (user v30 screenshots နောက် — နောက်ဆုံး ယန္တရား)

### v30 screenshots 6 ပုံ (BUILD v30 tag အတည်ပြု — v30 active) ဖြင့် ရှာတွေ့
| Artifact | ယန္တရား |
|---|---|
| နံရံ panel seam အဖြူ ဒလမ်းစင်းလိုင်း (ပါး) | v30 backing က gap ဖြည့်ပြီး — **gap ၏ နံရံကလေး (panel side faces)** 1px sliver အဖြစ် အလင်းကြောင့် **အဖြူ** ပေါ်ဆဲ — backing က ဖုံးမနိုင် |
| ကြမ်းပြင် diagonal pale လိုင်း (shot 4) | floorFull tile 30 ခု၏ seam ULP gaps → **အပြင် ground (sand) ပေါက်** |

### v31 Fix
1. **Seam cover battens 22 ခု** (CSGBox3D, m_wall, collision=false) — panel seam တိုင်း + ထောင့် 4 ခုမှာ
   3cm × 1.2cm-proud strips — slivers များကို ရုပ်ပိုင်းဆိုင်ရာ ဖုံး (device-independent!)
2. **FloorUnder** — tile grid အောက် floorFull တစ်ပုံစံ (12.22×10.22, top 1cm နိမ့်) — tile seam gaps မှ
   wood texture ပြ (ground ပေါက်ခြင်း ပိတ်)
3. CSG box 194 → 216 (+22 battens) — check_scene update

### စိစစ်အတည်ပြုချက်
- **SCENE_CHECK=PASS** ✓ / floor down-view — diagonal seam လိုင်း မရှိ ✓ / နံရံ — slivers ဖုံးပြီး (battens = စတင်းသော trim)

## ၃၂။ Final — Kit GLB structure ဖယ်ရှား + CSG rebuild + triplanar textures

### User final decision
Wall/floor/doorway/window kit GLB 12 မျိုး (wall, wallHalf, wallDoorway, wallDoorwayWide,
wallWindow, wallWindowSlide, wallCorner, wallCornerRond, floorFull, floorHalf, floorCorner,
floorCornerRound) **အားလုံး ဖယ်ရှား** — တံခါး leaf (CSG DoorPivot) ချန် — ဆိုင်ကို
CSG boxes + seamless textures နဲ့ ပြန်တည်ဆောက်။

### ပြောင်းလဲချက်များ
| ဖျက် | အစားထိုး |
|---|---|
| WP_* wall panels 18, FloorT tiles 34, FloorUnder, InnerSkin ×3, Battens 22 | WallBack/Left/Right CSG (visible), Floor (visible, wood plank texture) |
| wallDoorway GLB (WP_FrontDoor) | တံခါးပေါက် CSG (x 1.9..3.1 × y 0..2.2) + WallFrontHeader + leaf widen 1.16→1.2 |
| wallWindow GLB ×2 | ပြတင်းပေါက် ၂ ခု — sills/hdrs/columns CSG + GlassWin1/2 (translucent m_glass) |

### Textures (triplanar — box အားလုံးမှာ ဆက်စပ် per-box UV seam လုံးဝမရှိ)
- **m_wall** → wall_plaster.png (223,216,204 — kit အရောင်တူ) uv 0.5 (2m repeat)
- **m_floor** → floor_wood.png (warm planks) uv 1.0 (1m repeat)
- GLB file 30 ခု (kit + extracted pngs) ဖျက် — zip 192 → **162 files (1267 KB)**

### စိစစ်အတည်ပြုချက်
- SCENE_CHECK=PASS ✓ (CSG 199 / collidable 101 — v32 structure nodes စစ်ဆေး)
- renders: corner clean ✓ / floor planks — seam လိုင်း လုံးဝမရှိ ✓ / door + shopfront (awning, CLOSED sign, FOR SALE) ✓
- **ရလဒ်** — float32 seam/side-face sliver/sky-gap ယန္တရား အားလုံး မရှိတော့ပါ (kit mesh မရှိလို့)

## ၃၃။ Final — Photo textures (Polyhaven CC0) + normal maps

### ပြောင်းလဲချက်
Procedural texture (flat greige) ကို **Polyhaven CC0 photo texture** နဲ့ အစားထိုး —
filename မပြောင်း (m_wall/m_floor auto-update):

| Texture | Source (CC0) | အရောင် | Tile test (2×2) |
|---|---|---|---|
| wall_plaster.png | clay_plaster 1K | warm cream-beige (200,180,152) recolor | seam လုံးဝမမြင်ရ (edge 7.1) |
| floor_wood.png | oak_wood_planks 1K | warm oak (162,117,84) မူလအတိုင်း | seam မထောက် (plank joint အဖြစ် သဘာဝကျ) |
| wall_plaster_norm.png | clay_plaster nor_gl | normal_scale 0.35 (m_wall) | — |
| floor_wood_norm.png | oak_wood_planks nor_gl | normal_scale 0.6 (m_floor) | — |

- Normal maps — မျက်နှာပြင် အနုစိတ် မှုန်ဝါးမှု lighting ပေါ် မြင်ရ (triplanar နဲ့ အတူ အလုပ်လုပ်)
- Build script — copy list + ext_resource ids (+4/+5) + material builder normal props
- Renders စိစစ် — အတွင်း warm plaster (mottling မြင်ရ) / ကြမ်းပြင် oak grain / အပြင် sandy
  stucco + window frames မြင်ရ ✓ SCENE_CHECK=PASS ✓
- User က texture ကိုယ်ပိုင်ပို့လာရင် — assets/textures ထဲ့ filename တူပြောင်းပြီး
  rebuild လုပ်ရုံ (v33_textures.py ပုံစံတူ)

## ၃၄။ User textures — ambientCG/Polyhaven CC0 ၄ ခု + နံရံ inner/outer split

### User ပို့ texture များ (CC0) — တပ်ဆင်ရာနေရာ
| Texture | နေရာ |
|---|---|
| wood_planks (Polyhaven 1K) | ဆိုင်အတွင်း ကြမ်းပြင် တစ်ခုလုံး (m_floor + normal 0.6) |
| Tiles010 (ambientCG) | မီးဖိုချောင် နံရံ — back wall x 0.2..4.0 (WallBackK — KitchenCounter/WallShelf/stove နေရာ) |
| Concrete034 (ambientCG) | ထိုင်ခုံစားပွဲ ဧရိယာ အတွင်းနံရံ အများစု (m_wall — back/left/right/front inner) |
| Plaster001 (ambientCG) | ဆိုင်အပြင် နံရံ တစ်ခုလုံး (m_ext) |

### နံရံ inner/outer split (user အကြံနှင့်အတူ — CSGBox3D နှစ်ခု)
- နံရံ အထူ 0.2 → **0.1 (inner) + 0.1 (outer)** — visible plane မပြောင်း (အတွင်းမျက်နှာ/အပြင်မျက်နှာ နေရာအတိအကျ)
- Inner = concrete/tile၊ Outer = plaster — အတွင်း/အပြင် texture ခွဲထည့်ရန် ရှင်းလင်း
- WallBack inner ၃ ပိုင်း (concrete + tile + concrete)၊ front segments ၉ ခု inner/outer စုံ
- CSG 213 (+14) / collision 115 (+14) — check_scene မျှော်မှန်း v34 update

### Materials
- m_tile — Tiles010 + normal 0.8, uv 1.0, **roughness 0.25** (subway tile ရောင်ပြန်)
- m_ext — Plaster001 + normal 0.3, uv 0.75, roughness 0.9
- m_wall — Concrete034 + normal 0.5, uv 0.75 | m_floor — wood_planks + normal 0.6, uv 1.0, roughness 0.75
- ext_resource id 21..26 GLB နဲ့ တိုက်မိ (id 26 = kitchenFridge) → textures "31".."36" ပြောင်း — SupplyManager cascade error fix
- wall_plaster*.png ဖျက် (clay CC0 ကို concrete/plaster တွေ အစားထိုး)

### စိစစ်အတည်ပြုချက်
- SCENE_CHECK=PASS ✓ (boxes=213, collidable=115, items=13) — story/cook/customer/economy/supply အားလုံး
- renders: x2 floor planks ✓ / x4 concrete+door ✓ / x5 exterior plaster+windows ✓ / x6 kitchen tile+counter ✓

## ၃၅။ POS ကောင်တာ ရွှေ့ပြောင်း (တံခါးရှေ့ → အနောက်နံရံဘေး) — POSCounter parent group

### ရွှေ့ပြောင်းမှု
- လက်ရှိ ပြဿနာ — ကောင်တာ (x 2.2, z 0.2) က တံခါး (x 1.9..3.1) ရှေ့တည့်တည့်မှာ ရှိပြီး အဝင်/အထွက် လမ်းပိတ်
- အသစ် — **POSCounter parent (-4.9, 0, 0.2)** — အနောက်နံရံဘေး (PrepWallS ရှေ့၊ Table1 နဲ့ တံခါးကြား နေရာလွတ်)
- ဝန်ထမ်းလမ်းကြောင်း နံရံ-ကောင်တာကြား 0.65m (x -6.0..-5.35) ပါ

### Parent/Child ဖွဲ့စည်းမှု (Scene Tree) — တစ်ခုတည်း ရွှေ့လွယ်
```
Shop
└── POSCounter          (Node3D, position (-4.9, 0, 0.2))  ← ဒီ node တစ်ခုတည်း ရွှေ့လျှင် အစုံလိုက်ရွှေ့
    ├── CounterBody     (CSGBox3D, local (0, 0.5, 0))
    ├── CounterTop      (CSGBox3D, local (0, 1.04, 0))
    ├── PosMachine      (local (0, 1.11, 1.05))
    ├── PosScreen       (local (0, 1.25, 1.02))
    ├── PosScreenFace   (local (0, 1.25, 1.045))
    ├── PosKeypad       (local (0, 1.095, 1.16))
    ├── CashTray        (local (0, 1.14, 0.5))
    ├── MenuBoard       (local (-1.07, 2.45, 0), yaw -90° — အနောက်နံရံပေါ်)
    └── ItemTray1       (instance, local (0, 1.14, -0.8) — ကောင်တာပေါ် tray)
```

### အတူ ပြင်ထားသည်များ
- LampCounter (ပြားမီး) — (2.4, 0.2) → (-4.9, 0.2) ကောင်တာအပေါ်
- ORDER_SPOT (customer_manager.gd) — (-1.6, 0.9) → **(-3.7, 0.2)** ကောင်တာရှေ့ (ဖောက်သည် အော်ဒါနေရာ)
- STORY_DECO deco_menu path — Shop/MenuBoard → **Shop/POSCounter/MenuBoard** (v34 bug — path ပြောင်းရင်
  story hidden list က မမြင်လို့ MenuBoard အစပြုလို့ မြင်နေတာ +1 collision — fix)
- Navmesh — runtime bake လုပ်သဖြင့် အလိုအလျောက် ချိန်ညှိ ✓

### စစ်ဆေးချက်
- SCENE_CHECK=PASS ✓ (boxes=213, collidable=115, items=13) — ဖောက်သည် ORDER_SPOT အသစ် ရောက် ✓
- renders: x7 တံခါးရှေ့ လမ်းပွင့် ✓ / x8 ကောင်တာအသစ် (POS + tray + ပန်းချီ) ✓

## ၃၆။ နေရောင် Shadow Sawtooth/Acne fix (အနောက်နံရံ + အမိုးစွန် junction)

### ပြဿနာ (ဗီဒီယို အစီရင်ခံချက်)
- ဆိုင်အပြင် အနောက်နံရံ (အရိပ်ကျဘက်) + စောင်းအမိုးအောက်ခြေ ဆုံတဲ့နေရာမှာ
  shadow အစွန်း sawtooth/အစက်အပြောက် — Z-fighting မဟုတ် (Sun grazing ~14° + shadow map texel pattern)
- မပြင်ခင်/ပြင်ပြီး render A/B ၄ ဆင့် စမ်း (bias/blur/quality/distance) — dist 16 မှာ sawtooth လုံးဝပျောက်

### Sun (DirectionalLight3D) ချိန်ညှိချက်များ
| Setting | အဟောင်း | အသစ် | အကြောင်း |
|---|---|---|---|
| shadow_bias | 0.18 | 0.20 | junction acne လျှော့ |
| shadow_normal_bias | 1.5 | 2.2 | grazing နံရံ acne (3.0 က peter-panning — မကျော်ရ) |
| shadow_blur | 2.5 | 6.0 | sawtooth edge → နူးညံ့ gradient |
| directional_shadow_max_distance | 32 | 16 | texel 1.6cm → 0.8cm — teeth ပြောင်း |
| directional_shadow_blend_splits | off | true | PSSM split boundary patchy ပျောက် |
| soft_shadow_filter_quality (project) | 3 | 4 | dither noise နူးညံ့ (desktop+mobile) |

### Trade-off စစ်ဆေးပြီး
- အဝေး (16m အပြင်) မြို့ပြ shadow မှိန် — background အတွက် မမြင်ရလွယ် ✓
- အတွင်းပိုင်း ပြတင်းပေါက်အရိပ်/ပစ္စည်း contact shadow — peter-panning မရှိ ✓ (x4/x5 renders)

## ၃၇။ တံခါးဝ Threshold Z-fighting fix (အဖြူ CSG box ထပ်နေ flicker)

### ပြဿနာ (ဗီဒီယို အစီရင်ခံချက်)
- တံခါးဖွင့်ပြီး အောက်ငုံကြည့်ရင် အတွင်း သစ်သားကြမ်းပြင် နားမှာ အပြင်အဖြူ CSG box
  (DoorPath/SidewalkShop) ထပ်နေသလို Z-fighting ဆင်တူ flicker — camera ရွှေ့ရင် ပိုထင်
- အကြောင်းရင်းခံ ၂ ခု — ကြမ်းပြင် (top y 0) နှင့် ထပ်နေတဲ့ မျက်နှာစာများ:
  ၁) SidewalkShop (top y 0) — z 3.0..3.2 strip က ကြမ်းပြင် footprint ထဲ ထွက်နေ (exact coplanar)
  ၂) DoorPath (top y +0.005) — z 3.1..3.2 lip က ကြမ်းပြင်အပေါ် 5mm စောင့်နေ (နီးစပ် coplanar)
- phone GL renderer မှာ grazing မြင်ကွင်းရှိရင် flicker ထင်ထင်မြင်ရ (desktop render မှာ မထင်)

### ပြင်ဆင်ချက်များ (overlap လုံးဝ ဖယ် — ဆက်စပ်မှု shared edge)
| Node | အဟောင်း | အသစ် |
|---|---|---|
| SidewalkShop | z 3.0..5.6 (26×0.2×2.6 @ z 4.3) | z 3.2..5.6 (26×0.2×2.4 @ z 4.4) |
| DoorPath | z 3.1..6.1 (2.4×0.2×3.0 @ z 4.6) | z 3.2..6.1 (2.4×0.2×2.9 @ z 4.65) |

- ကြမ်းပြင် (z ..3.2) နဲ့ နှစ်ခုလုံးကို z 3.2 မှာ အတိအကျ ထိစေ — overlap မရှိ → flicker မဖြစ်နိုင်
- ဖောက်သည် navmesh (runtime bake) — shared edge ဆက်စပ်မှု မပြောင်းလဲ ✓
- SCENE_CHECK=PASS ✓ — crouch grazing render စစ်ပြီး — threshold မျက်နှာစာ သန့်ရှင်း ✓

## ၃၈။ ရေခဲသေတ္တာ မော်ဒယ်အသစ် အစားထိုး (Polyfork fridge-freezer — CC BY 4.0)

### အစားထိုးချက်
| | အရင် kitchenFridge.glb | အသစ် fridge-freezer-fb9b5a.glb |
|---|---|---|
| အရွယ် | 0.43×0.92m (mini — scale 2.2 မြှင့်သုံး) | **0.9×1.9m တကယ့်အရွယ် (scale မလို)** |
| Triangles | 250 | 344 (ဖုန်းအတွက် ပေါ့ပါး) |
| တံခါး nodes | doorFridge/doorFreezer | door-fridge/door-freezer (fallback နှစ်မျိုးလည်း) |
| အတွင်းပိုင်း | — | shelf အပြည့်ပါ (ဖွင့်လိုက်ရင် မြင်ရ) |

- နေရာ — Kitchen အနောက်အနောက် corner (x -4.5, z -6.36 အနီး) — collision/slots/light/sound အပြင်အထား အတိုင်း
- တံခါး ဖွင့်ရိုး +1.9 rad (အနောက်နံရံဘက် ဖွင့် — လမ်းကြောင်း မပိတ်) — E နှိပ် → ဖွင့်/ပိတ် + အသံ + InsideLight
- fridge.gd — door name fallback ထည့် (kebab/camelCase) — `or` expression bug (bool ပြန်) ဖြေရှင်း
- ဂိမ်းထဲ GLB ထည့်ရင် editor က auto-import လုပ်သည် (.godot/imported cache ထည့်ပါရှိ)

### License credit (CC BY 4.0 — မဖျောက်ရ)
**Fridge Freezer by Polyfork** (https://polyfork.dev/asset/fridge-freezer-fb9b5a) — licensed under **CC BY 4.0** (https://creativecommons.org/licenses/by/4.0/)

## ၃၉။ 3D Model "ပုံစံပျက်" စစ်ဆေးရလဒ် (v38 fridge + Godot version A/B)

### မို့ဘက် (agent sandbox) စမ်းသပ်ချက် — ပုံစံ မပျက်ပါ
| စမ်းသပ် | ရလဒ် |
|---|---|
| GLB data | POSITION/NORMAL/COLOR_0 အားလုံး **FLOAT32, non-interleaved, normalized မဟုတ်** — version-safe (Draco/KTX2/extension မပါ) |
| Godot 4.5 stable official | ဂိမ်းထဲ fridge render (closed + open) — ပုံစံမျှမပျက် ✓ |
| Godot 4.4.1 stable official | အတူတူပဲ — **pixel-identical (diff = 0)** ✓ |
| Godot 4.3 stable official | fridge region သန့်ရှင်း (ကွာခြားချက် = HUD font/AA အနည်းငယ်သာ) ✓ |
| ZIP packaging | `.godot` cache folder မပါဝင်ဘူး — ဖြန့်တိုင်း fresh import ဖြစ် |

→ **Godot 4.3 / 4.4.1 / 4.5 stable သုံးခုလုံးမှာ ဒီ model တူညီစွာ render ရ — version ကြောင့် ပုံစံပျက်မဟုတ်ဘူး (ဒီ model အတွက်)**

### မင်းဘက်မှာ ပုံစံပျက်နေရင် — စစ်ရန် checklist
1. **အရင် ဖြန့်ထားတဲ့ folder ကို လုံးဝ ဖျက်ပြီး** v39 zip ကို အသစ် ဖြန့်ပါ —
   အရင် folder ထဲက ဖိုင်အဟောင်း/cache အရော (mixed) က အဖြစ်များဆုံး အကြောင်းရင်းခံ
2. Godot မှာ ပထမဆုံးဖွင့်ရင် **import bar (ညာအောက်) ပြီးသည်အထိ စောင့်ပါ** —
   fridge-freezer-fb9b5a.glb import ပြီးမှ Run
3. Godot version စစ်: **Help → About** — 4.3 အောက်ဆိုရင် (4.2/4.1/beta) —
   **4.5 stable** သုံးပါ (project က 4.5 နဲ့ ဖန်တီးထား)
4. Run ပြီး **မပျက်သေးရင်** — screenshot တစ်ပုံ + Godot version ပေးပို့ပါ →
   အဲဒီ path (PC Vulkan/phone GPU) အတွက် ချက်ချင်း ပြင်ပေးပါမယ်

## ၄၀။ Godot 4.7.2 အတည်ပြု + ဖုန်း GPU-safe fridge fix (v40)

### Version အတည်ပြု
- 4.7.2 stable (18 Aug 2026) ထွက်ရှိပြီးသား — ဂိမ်းကို **Godot 4.7.2 Android editor (ဖုန်း)** မှာ run သည်
- မို့ဘက် tooling (4.5) က နောက်ကျနေတာ ဝန်ခံ — **4.7.2 stable Linux ကို download ပြီး တိုက်ရိုက်စမ်းပြီးပါပြီ**
- 4.7.2 မှာ game project import — error သုည — fridge render (closed/open) — **ပုံစံမပျက်** (Linux/GL path)

### ဖုန်းဘက် ပုံစံပျက် ဖြစ်စွာများကို ကာကွယ် (v40 fix)
| ပြောင်းလဲချက် | အကြောင်းရင်းခံ |
|---|---|
| GLB bake — COLOR_0 vertex colors → **per-primitive flat materials** (m_BodyGray/m_DoorTan/m_TrimDark/m_ShelfBrown/m_MidBrown) | vertex color path မှာ version/GPU အလိုက် ကွာခြားမှု (4.7.2 မှာ VC path က dark double-convert ဖြစ်) — flat material = ဘယ် GPU မှာမဆို တူညီ |
| `meshes/generate_lods=false` (.import) | automatic mesh LOD + vertex colors glitch class (godotengine issue #57608) — ဖုန်း mobile renderer မှာ LOD သုံးသည် |
| geometry/nodes မပြောင်း (344 tris, door-fridge/door-freezer pivots, AABB 0.9×1.9×0.588) | gameplay အားလုံး အတိအကျ အတိုင်း |

- verify — 4.7.2 standalone + in-game (closed/open) renders + 4.5 SCENE_CHECK=PASS
- အရောင် — bake ပြီး အရောင်က Polyfork မူလ intended albedo (raw linear) — VC path ထက် မှန်တယ်

### မင်းဘက်မှာ စမ်းရန်
1. အရင် folder **လုံးဝ ဖျက်ပြီး** v40 zip အသစ် ဖြန့်ပါ
2. Godot 4.7.2 မှာ ဖွင့်ရင် import bar ပြီးသည်အထိ စောင့် → Run
3. fridge ပုံစံ ပုံရိပ် စစ်ပါ — (ကျန်နေရင် screenshot + version ပေးပို့ပါ)

## ၄၁။ တံခါးဖွင့် ချို့ယွင်းချက် ရှာဖွေ + fix (door debounce)

### စစ်ဆေးချက် (4.7.2 + 4.5 နှစ်ခုလုံး — တကယ့် E input path)
| စမ်းသပ် | ရလဒ် |
|---|---|
| E တစ်နှိပ် = toggle တစ်ချက် | ✓ frame-by-frame verify — FLIP တစ်ခါပဲ (f27/f106) |
| rotation tween 0 → 1.9 → 0.0 | ✓ အတိအကျ (open/close) |
| InsideLight / Sound / hint စာ | ✓ စင်စစ် sync |
| script error | သုည |
| door swing (ဘေးထောင့် render) | ✓ နံရာထိမထိ — hinge မှန် |
| GLB bake နဲ့ nodes/pivots | ✓ byte-equal — bake က door mechanics မထိ |

### ဖြစ်နိုင်စွာမြင့်တဲ့ အကြောင်းရင်းခံ (ဖုန်းပေါ်မှာသာ)
**Grab ခလုတ် touch double-fire** — ဖုန်း screen မှာ tap လျှင် touch bounce (press→release→press
ထက်ဝက်စက္ကန့်အတွင်း) ဖြစ်တတ်ပြီး — `is_action_just_pressed` နှစ်ခါ ဖြစ်သွားလျှင် door ဖွင့်ပြီး
**ချက်ချင်း ပိတ်သွား**သည် = "ဖွင့်တာ ချို့ယွင်းနေသလို" မြင်ရသည် (PC keyboard မှာ မဖြစ်)

### v41 fix — toggle debounce
- `toggle_door()` ထဲ `_door_busy` guard — tween 0.5s မပြီးမချင်း နောက်ထပ် toggle လျစ်လျှူရှု
- double-press test — 0.12s အတွင်း နှိပ်နှစ်ခါ → FLIP **တစ်ခါပဲ** — door ဖွင့်ပြီးသား ပြန်မပိတ် ✓ (4.7.2 + 4.5)
- single tap/E အလုပ်လုပ်ပုံ မပြောင်း (guard က tween ကြာမှာပဲ ဆောက်)

### မင်းဘက်မှာ စမ်းရန်
1. အရင် folder ဖျက်ပြီး v41 အသစ် ဖြန့် → import စောင့် → Run
2. fridge တံခါး — Grab tap / E — **ဖွင့် → ပြန်မပိတ်တော့ဘူး ဆိုရင် ပြင်ပြီးသား**
3. တကယ်တမား တခြား ချို့ယွင်းချက် (ဥပမာ — အသားသိမ်းတာ မရ / hint စာ မှား) ကျန်နေရင် —
   **ဖြစ်နေတဲ့ အချိန်ရဲ့ screenshot (error စာ ပါရင် ပါအောင်)** ပေးပို့ပါ Brother →
   အဲဒီ function သီးသန့် ချက်ချင်း ပြင်ပေးပါမယ်

## ၄၂။ Door အတွင်းလှည့်ဝင်တာ ပြင် — ပုံစံမှန် fridge door (v42)

### အကြောင်းရင်းခံ
- v38 ကတည်းက rotation **+1.9** သုံးထား ("နောက်နံရံဘက် ဖွင့်" လို့ ရည်ရွယ်)
- geometry သုံးသပ် — hinge က fridge **ဘယ်ဘက် edge** (local x=-0.3) / front face +z —
  +1.9 လှည့်လျှင် door leaf က **cabinet interior ထဲ ဖြတ်ဝင်ပြီး နောက်နံရံဘက် ထိုးဝင်**သွားသည်
  (z 0.263 → -0.80 — body back -0.325 ကျော်) = တံခါးက အတွင်းဘက်ထဲ လှည့်သွားသလို မြင်ရ
- ပုံစံမှန် fridge door = hinge မှ **အပြင်ဘက်** လှည့်ရမည် → **rotation -1.9**

### ပြင်ဆင်ချက် (FRIDGE_GD — fridge.gd)
- `rotation:y` target: `1.9` → **`-1.9`** (is_open အခါ) — တံခါးနှစ်ခါလုံး အပြင် (အနောက်တောင်ဘက်) sweep
- swept region (world) x -5.23..-4.95 / z -6.01..-5.21 — **props/နံရံ လွတ်** (ကြိုတွက်ပြီး)
- v41 debounce guard ဆက်ရှိ (double-press ကာကွယ်)

### Verify (4.7.2 + 4.5)
- open → rot **-1.9** ✓ / close → 0.0 ✓ / double-press → door ဖွင့်ပြီးသား တည် ✓
- render (SW-front angle) — တံခါးနှစ်ခါ အပြင်လှည့်ထွက် — **door အတွင်းမျက်နှာပြင် storage racks မြင်ရ** —
  interior shelves/light ကြည့်လို့ရ — cabinet ထဲ ဝင်တာ သုည ✓
- SCENE_CHECK=PASS ✓

### မင်းဘက်မှာ
1. အရင် folder ဖျက်ပြီး v42 ဖြန့် → import စောင့် → Run
2. fridge ဖွင့်ရင် တံခါးနှစ်ခါလုံး **အပြင်ဘက် အပွင့်ဆီ လှည့်ထွက်မည်** — ပုံစံမှန် fridge အတိအကျ

## ၄၃။ အပြင်နံရံ texture အစွန်းအထင်း + အလင်းကျရာ အဖြူဖြစ်တာ ပြင် (v43)

### ဖြစ်စွာများ (4.7.2 render နဲ့ ပြန်ဖော်ဖမ်း ✓)
- ဆိုင်အပြင် front wall နေရောင်ကျရာမှာ **အဖြူဖြစ်ပြီး texture ပျောက်** (CSG Box ထင်)
- နေရာအစွန်းမှာ **diagonal seam အစွန်းအထင်းများ** (ကင်မရာလှည့်ရင် ထင်ရှား)

### အကြောင်းရင်းခံ ၂ ခု
| အကြောင်းရင်းခံ | အသေးစိတ် |
|---|---|
| **normal map မ seamless** | ext_plaster_norm (ambientCG Plaster001 မှ တိုက်ရိုက်ကူး) — tile ဘီးစပ် jump +27% (interior noise ထက်) — triplanar world-space မှာ 1.33m တစ်ခါ tile — နေရောင်အောက်မှာ crease line ဖြစ် |
| **m_ext albedo tint ပျောက်** | texture မှာ 211/255 (တော်တော်ဖြူ) × albedo_color 1.0 — sun 1.0 + ambient 0.28 → diffuse clipping → texture detail ပျောက် |

### ပြင်ဆင်ချက်
1. **ext_plaster.png + ext_plaster_norm.png → seamless** — periodic weighted blend
   (`s(t) = 0.5−0.5·cos(2πt/N)` — half-shifted copy နဲ့ blend — periodic အာမခံထား —
   normal map = vector blend + renormalize) — seam excess **+27% → +10%** (crease line ၂ ဆနီနီး နည်း)
2. **m_ext albedo tint restore** — MATERIALS ထဲက မူလ (0.84, 0.83, 0.82) ပြန်သုံး (tex_materials path မှာ
   (1,1,1) အစား) — sunlit wall မှာ texture မြင်ရ

### Verify (4.7.2 + 4.5)
- render — sunlit wall **texture အပြည့်အဝမြင်ရ** (mean RGB 227/226/219 — washed မဖြစ်) + **diagonal seams ပျောက်** ✓
- အတွင်း texture များ (seat_concrete/kitchen_tile/floor_wood) **မထိခိုက်** (ext_plaster ချည်းပဲ ပြင်)
- အခြား material tint များ မပြောင်း (m_ext ချည်း) ✓ / SCENE_CHECK=PASS ✓

### မင်းဘက်မှာ
1. အရင် folder ဖျက်ပြီး v43 ဖြန့် → import စောင့် → Run
2. ဆိုင်အပြင် နံရာထောက်နာမှာ ကင်မရာလှည့်ကြည့်ပါ — နေရောင်ကျရာမှာ plaster texture မြင်ရပြီး အစွန်းအထင်း မရှိတော့ဘူး

## ၄၄။ v43 ရဲ့ texture pattern နှစ်ဆထပ်တာ ပြင် — local fold seamless (v44)

### မင်းတွေ့ခဲ့တာ (မှန်ပါတယ် Brother)
အပြင်နံရံမှာ texture pattern **နှစ်ဆထပ်နေသလို** ထင်ရှားတာ — စစ်ကြည့်တော့ **v43 ရဲ့ seamless နည်း** ကြောင့်:
- v43 က periodic weighted blend သုံး — texture တစ်ခုလုံးကို half-shifted ghost copy နဲ့ ရောလိုက်
- **half-tile autocorrelation = 1.000** (ORIG -0.078) — pattern လုံးဝ နှစ်ဆထပ်နေ (သင်္ချိုင်းနည်းအားဖြင့် အတည်ပြု ✓)
- နံရံ boxes geometry က flush တွည့် (overlap သုည) — geometry ဘက်က ပြဿနာ မဟုတ်

### v44 fix — local fold (ghost-free seamless)
- roll N/2 → seam ကို အလယ် cross ပြောင်း → seam axis အစောက် **mirror-fold** (band 160px = tile 15% သာ)
- albedo: single fold — seam/noise **1.26 → 1.06**, ghost-autocorr **-0.075** (ORIG အတိုင်း — နှစ်ဆမရှိ)
- normal: double fold — seam/noise **1.23 → 0.42** (interior ထက်တောင် ချော), ghost-autocorr **0.14** (ORIG အတိုင်း)
- 2x2 tile montage မြင်ကွင်းစစ် — seam/X-pattern/နှစ်ဆထပ်တာ **သုည** ✓

### Verify (4.7.2)
- render — sunlit wall texture သဘာဝကျစွာမြင်ရ + diagonal seam မရှိ + pattern နှစ်ဆမထပ် ✓
- m_ext tint (0.84,0.83,0.82) / door fix / debounce — ဆက်ရှိ ✓ / SCENE_CHECK=PASS ✓

### မင်းဘက်မှာ
အရင် folder ဖျက်ပြီး v44 ဖြန့် → import → အပြင်နံရာမှာ ကင်မရာလှည့်ကြည့်ပါ —
texture နှစ်ဆထပ်တာ မရှိတော့ဘဲ plaster သဘာဝကျမြင်ရပါမယ်

## ၄၅။ polyfork ဆိုင်တံခါး 3D Model တပ်ဆင် (v45)

### Model ရွေးချယ်မှု
- polyfork.dev catalog (GitHub public mirror) ထဲ door ၂၁ မျိုး စစ် — **door-set-single-04e5f0**
  (university kit — 402 tri — CC BY 4.0) ရွေး — dark wood leaf + glass window + dark frame —
  leaf 0.863×2.016m / frame 1.0×2.1m — ဆိုင်အဝ 1.2×2.2m နဲ့ scale (1.395, 1.052, 1) နဲ့ အတိအကျ ကျ

### GLB prep (scripts/glb_prep_door.py)
- **frame node ဖယ်** (ဆိုင်နံရံမှာ ကိုယ့် jamb ရှိပြီး) — leaf + leaf-glass ချည်း
- **COLOR_0 → per-color materials bake** (v40 fridge pipeline အတိုင်း — phone GPU/version-safe —
  issue #57608 ကာကွယ် — generate_lods=false .import)
- glass အရောင် (steel-blue) = roughness 0.3 / အခြား = 0.85

### Integration (logic အားလုံး မထိခိုက်)
- **DoorModel** (GLB instance) = Shop/DoorPivot အောက် — pivot နဲ့ အတူ လှည့်
- **hinge fix** — GLB door-leaf node မှာ glTF `matrix` property (t = -0.426, 0, 0.055) —
  leaf mesh က hinge pivot အနီး သိမ်းထားသဖြင့် DoorModel pos = (0.594, 0, -0.055) — hinge = DoorPivot origin ✓
- **greybox Door CSG** = visible=false + use_collision=false (အမြင် GLB က အစားထိုး)
- **DoorColl** (StaticBody3D + BoxShape 1.2×2.12×0.06) = DoorPivot အောက် — collision ဆက်ရှိ
  (hidden CSG ရဲ့ collision မထောက်ပံ့နိုင်တာ ဖြေရှင်း — customers/nav/interact မထိခိုက်)
- HandleModelOut/In (steel) — GLB leaf ရဲ့ မျက်နှာနှစ်ဘက်မှာ
- story.gd toggle/hint/customer logic — **မပြောင်း** (door var, toggle_door_manual, 1.9 rad အတွင်း swing)

### Verify (4.7.2 + 4.5)
- E ဖွင့် → pivot 1.9 (အတွင်း swing) ✓ / E ပိတ် → 0.0 ✓ / hint "တံခါး ဖွင့်ရန်/ပိတ်ရန်" ✓
- render — ပိတ်အခြေ — leaf 1.2m opening အပြည့် (glass + handle + notice panel မြင်ရ) ✓ /
  ဖွင့်အခြေ — အတွင်း swing — interior အပြည့်မြင်ရ ✓
- SCENE_CHECK=PASS (v45 expectations နဲ့ update — CSG 215 / collision CSG 114 / DoorModel+DoorColl) ✓

### မင်းဘက်မှာ
အရင် folder ဖျက်ပြီး v45 ဖြန့် → import စောင့် → Run — ဆိုင်တံခါးက polyfork 3D model
(dark wood + glass) ဖြစ်သွားပါမယ် — ဆိုင် ဝယ်ပြီး E နှိပ်ပြီး ဖွင့်/ပိတ် လုပ်နိုင်တယ်

## ၄၆။ polyfork ဆိုင် Counter 3D Model တပ်ဆင် (v46)

### Model ရွေးချယ်မှု
- polyfork catalog ထဲ counter ၁၁ မျိုး စစ် (service/cafe/diner/bar/reception) —
  **service-counter-module-3072ff** (modern-restaurant-cafe kit — 282 tri — CC BY 4.0) ရွေး —
  wood body + cream top + kick base — theme ကိုက်ဆုံး + အသေးဆုံး mesh
- mesh floor-aligned centered (x ±1, y 0..0.95, z ±0.375) — scale (1.4, 1.1368, 1) = 2.8 long ×
  **top 1.08 (greybox top နဲ့ အတိအကျ)** × 0.75 deep — yaw +90° (model +z → ဖောက်သည်ဘက် +x)

### GLB prep (scripts/glb_prep_counter.py)
- COLOR_0 → per-color materials bake (5 groups — wood/dark accent/cream top/kick/trim) —
  v40/v45 pipeline အတိုင်း — phone-safe — generate_lods=false

### Integration (logic မထိခိုက်)
- **CounterModel** (GLB) = Shop/POSCounter အောက် — POS machine/CashTray/MenuBoard/ItemTray မပြောင်း
- greybox **CounterBody/CounterTop** = visible=false + use_collision=false (inert ကျန်)
- **CounterColl** (StaticBody3D + BoxShape 0.75×1.08×2.8) — volume = GLB visual အတိအကျ —
  **BoxShape က node origin centered ဖြစ်သဖြင့် body position = (0, 0.54, 0)** (box y 0..1.08) —
  ⚠️ ပထမအကြိမ် (0,0,0) ထားမိ — box က y -0.54..+0.54 ဖြစ်ပြီး ItemTray (RigidBody) 0.577 မှာ
  နစ်ဆင်းသွား (v45 မှာ 1.114) — v45-zip နဲ့ တိုက်စစ်ပြီး ဖမ်းပြင် ✓

### Verify
- ItemTray1 ရပ်နေရာ **1.1138 = v45 အတိအကျ** ✓ / POS machine top ပေါ် ✓
- render — ဖောက်သည်ဘက် wood front + cream top + POS machine ✓ / staff ဘက် top view ✓
- door test (4.7.2 + 4.5) ✓ / SCENE_CHECK=PASS (collision CSG 112 — v46 expectation) ✓

### မင်းဘက်မှာ
v46 ဖြန့် → import → Run — ဆိုင်ရှေ့ counter က polyfork wood counter ဖြစ်သွားပါမယ် —
POS machine/tray/menu အားလုံး အသစ် counter အပေါ်မှာ မှန်မှန်ရှိနေတယ်

## ၄၇။ polyfork စားပွဲ + ကုလားထိုင် 3D Model တပ်ဆင် (v47)

### Model ရွေးချယ်မှု
- catalog ထဲ table ၇၅ / chair ၂၇ စစ် — **bistro-table-877a6d (208 tri) + bistro-chair-7c354d
  (624 tri)** — modern-restaurant-cafe kit (v46 counter နဲ့ အတူတူ kit!) ရွေး —
  table = tan top + cream pole + brown base / chair = bentwood hoop-back + tan seat
- table mesh floor-aligned centered (±0.35, top 0.75) → scale (1.286, 1.04, 1.286) =
  0.90 ကျယ် × **top 0.78 (greybox top+cloth အမြင့် အတိအကျ)** — plate/cup များ မှန်ရန်
- chair backrest -z (vertex analysis) — chairCushion ဟောင်းနဲ့ facing တူ — wrap yaw+π ဆက်

### Integration (story/collision logic အပြည့်အစုံ သိမ်း)
- **TableN_Model** GLB × 7 (Table1-3, 5/6, O1/O2) — Table4 = runtime spawn
  (customer_manager `_add_table_model` အသစ်)
- greybox Top/Pole/Base/Cloth = **coll_only meta** (`metadata/coll_only = true`) —
  story.gd `_set_node` က visible မပြန်ဖွင့် (buy လုပ်လို့ greybox+GLB နှစ်ဆယ့် မထပ်ရ) —
  collision toggle ဆက်အလုပ်လုပ် (buy → collision ON / navmesh မှန်)
- **ကုလားထိုင် ၁၃ ခုလုံး** (Chair1-6, N1-4, O1-4) — chairCushion.glb → shop-chair.glb
  swap (wrap offset (0,0,0) scale 1 — self-centered real-size)
- chairCushion runtime preload (customer_manager CHAIR_MODEL) လည်း swap ပြီး

### v47 မှာ ဖမ်းမိသော bug — duplicate ExtResource id
- ပထမအကြိမ် — table ext id = len+11 → **kitchenStove.glb** slot နဲ့ ထိပ်တိုက် —
  loader က stove mesh ပြန်ပေး (table model နေရာ မီးဖို ပေါ်နေတာ render နဲ့ ဖမ်းမိ) —
  ဒုတိယအကြိမ် — len+30 → **ext_plaster.png texture** slot (len+11..36 အပြည့် မလွတ်) —
  duplicate id → main.tscn instantiate တစ်ခုလုံး ပျက် ("Scene instance is missing") —
  **နောက်ဆုံး = len+40** (computed slot အားလုံး ပြင်ပ) ✓ probe နဲ့ အတည်ပြု

### Verify
- story sim — buy table_kit → Table1_Model ပေါ် + greybox hidden + collision ON ✓ /
  reveal_next_table ×2 → Table2/3_Model ✓ / Table4 runtime GLB ✓
- ItemPlate1 အသစ် top ပေါ် settle (0.800) ✓ / Chair1 gpos (-1.5, 0, 0.05) အတိအကျ ✓
- render — dining (bistro tables + bentwood chairs + communal + stools) ✓ / outdoor ✓
- door + counter test (4.7.2) ✓ / SCENE_CHECK=PASS (4.5 — Table checks v47 နဲ့ update) ✓

### မင်းဘက်မှာ
v47 ဖြန့် → import → Run — dining စားပွဲ/ကုလားထိုင်အားလုံး polyfork bistro စုံ ဖြစ်သွားပါမယ် —
(table_kit ဝယ်မှ စားပွဲများ ပေါ် — story logic မပြောင်း) — polyfork model ၅ ခုပြီး (door/fridge/
counter/table/chair) — communal table + ခုံတောင်းများက CSG အတိုင်း ကျန် (နောက် လိုအပ်လျှင်)

## ၄၈။ polyfork NYC City Kit — ဆိုင်အပြင် မြို့ပြအချောထည် (v48)

Phase 6 (တတိယပိုင်း) ရဲ့ CSG greybox မြို့ပြ (တိုက်ခန်း A/B + fake ပြတင်းပေါက် + primitive
ဓာတ်တိုင်/သစ်ပင်) တစ်ခုလုံးကို **polyfork — New York City Kit**
(https://polyfork.dev/kit/nyc-city-kit-fbca88) က အစိတ်အပိုင်း **၂၆ ခု** ရွေးယူပြီး အချောထည်
low-poly models ဖြင့် အစားထိုးသည်။ Kit contract — 1 unit = 1m / building floors 3m pitch /
4m grid — project scale နှင့် တိုက်ရိုက်ကိုက်ညီသည် (scale/re-export မလို)။

### Pipeline — script ၂ ဆင့် (scripts/ folder တွင် သိမ်း)

1. **glb_prep_city.py** — polyfork CDN (`/cdn/{id}.glb` — account မလို) မှ GLB ၂၆ ဖိုင် →
   node transform (TR quaternion + scale) ကို vertices ပေါ် အပြည့်အစုံ apply →
   **COLOR_0 vertex color ကို 1/16 step quantize** (kit ရဲ့ per-face tint variation စုစည်းမှု —
   exact color grouping 1475 prims → 255 prims) → per-color flat PBR materials
   (metallic 0 / roughness 0.85 — v38 fridge bake pipeline အတိုင်း phone-safe)။
   GLB writer မှာ `buffers` + `bufferViews` (accessor index များ) ပြည့်စုံရန် —
   အရင်ဆုံး valid=false import bug ၂ ခု ပြင်ခဲ့ရသည် (merge script တွင်လည်း accessors
   index ပြန်ပြင်)။
2. **glb_city_merge.py** — PLACEMENTS စာရင်း (39 instances — yaw 90° steps + 4m grid) →
   rotated footprint bounds တိုင်း → ရှေ့မျက်နှာ z 14 (တန်း ၁) အတိအကျ ညှိ →
   **မြို့ပြတစ်ခုလုံး GLB တစ်ဖိုင်တည်း** (`city-kit-nyc.glb` — instances 39 / **materials 61** /
   ~49k tris / 3.8MB) — model တစ်ခုချင်း instancing ထက် draw calls အကြီးအကျယ် သက်သာသည်။

### နေရာချထားမှု (39 instances — 26 models)

| အမျိုးအစား | Model များ |
|---|---|
| မျက်နှာချင်း တန်း ၁ (front z 14) | narrow-walk-up (x −12) / brownstone-row-house (−6) / one-storey-shop-row (4) / brick-tenement (14) |
| တန်း ၂ — skyline | office-tower h28 (x −10) / art-deco-setback-tower h60 (0) / postwar-apartment-slab h50 (16) |
| လမ်းဘေး တိုက်များ (canyon) | prewar-apartment-house h41 × 2 (x ±20, yaw ±90°) |
| မီးတိုင်များ | street-lamp × 4 (CSG ဟောင်း နေရာများ — arm လမ်းဘက်) / traffic-light × 2 / globe-lamp |
| သစ်ပင် | street-tree × 5 (နေရာဟောင်းများ — canopy နံရံ မထိရန် shop ဘက် z 4.7) |
| ပလက်ဖောင်း props | fire-hydrant / mailbox / park-bench × 2 / wire-trash-basket × 2 / bike-rack / newspaper-box / hot-dog-cart / newsstand |
| လမ်းပေါ် | manhole-cover × 2 (flat deco) + yellow-cab / city-bus / delivery-truck (far curb parking — static) |
| အမိုင်းပေါ် | rooftop-water-tower (tenement roof h23) / rooftop-ac-unit × 2 (brownstone h17 / office h28) |

**ဖယ်ရှားပြီးများ** — BldgA/B greybox + fake ပြတင်းပေါက် 20 + တံငါ့/ဝင်ပေါက် greybox +
doorwayFront/doorwayOpen GLB (ext resource 2 ခု ပါ — orphan import မကျန်ရန် copy list + `.import`
ရှင်းလင်း) + CSG ဓာတ်တိုင် 4 (pole/arm/head) + CSG သစ်ပင် 5 (trunk/leaf)။
Ground 40×40 → **64×70** ချဲ့သည် (kit buildings z 40 အထိ မြေပြည့်စေရန်)။

### Collision — invisible CSG proxies (CK_ × 34)

GLB mesh ထဲ collision မပါ (တစ်ဖိုင်တည်း merge ဖြစ်နေသဖြင့်) — build script က **CK_ prefix
invisible CSGBox3D proxies 34 ခု** (`metadata/coll_only` + `visible = false` + `use_collision`)
emit သည် — buildings footprint 9 / lamp pole 0.25² × 4 / tree trunk 0.3² × 5 /
traffic-light တိုင် 2 / globe တိုင် 1 / ကား full box × 3 / props 10 (cart / newsstand / mailbox /
newspaper-box / hydrant / bench × 2 / trash × 2 / bike-rack)။ Manhole + အမိုင်းပေါ် props —
collision မပါ (deco စည်းမျဉ်းအတိုင်း)။ ဖောက်သည် spawn လမ်းကြောင်း / navmesh — မပြောင်း။

### Performance

| | Phase 6 (တတိယပိုင်း CSG) | v48 CityKit |
|---|---|---|
| မြို့ပြ visual draw calls | ~205 (CSG တစ်တုံး = ၁ draw) | **~77** (CityKit 61 + dash/deco 16) |
| primitives (tris) | ~98k | **~49k** |
| အမြင်အရည်အသွေး | greybox + fake ပြတင်းပေါက် | အချောထည် NYC buildings/props/vehicles |

Shadow / OmniLight အသစ် မထည့် (စည်းမျဉ်းအတိုင်း) — အားလုံး static။

### License

- **New York City Kit by Polyfork** — https://polyfork.dev/kit/nyc-city-kit-fbca88 — free;
  **commercial use အားလုံး OK (ဂိမ်းဖြန့်/ရောင်းပါ OK) — attribution မလို**။
  Mesh files (GLB) တွေကို **CC BY 4.0** (https://creativecommons.org/licenses/by/4.0/)
  alternative အဖြစ်လည်း သုံးနိုင်သည် (credit နှင့်အတူ ဖြန့်လျှင်)။
  ဒီ project မှာ bake/merge ပြင်ဆင်ထားသော GLB သာ ပါဝင်ပြီး polyfork ရဲ့ `.mjs` source
  မပါဝင်ပါ (license အရ ပြန့်နှံ့မလုပ်ရ)။

### Verify

- check_scene (4.5 headless) — **SCENE_CHECK=PASS** / boxes 215 (CK_ proxies 34 ပါ) /
  collidable 144 / omnis 7 / shadow 6 ✓ — pick/cook/customer AI/economy/story စနစ်များ
  အားလုံး အလုပ်လုပ်ဆဲ ✓
- 26 model contact sheet — orientation / color / real-scale တစ်ခုချင်း အတည်ပြု
  (buildings front = +z → yaw 180 / lamp arm = +x / vehicles front = +z) ✓
- Render မြင်ကွင်း 4 ခု — တံခါးရှေ့ (brownstone fire-escape အတန်း + cab/bus + lamp arm
  လမ်းပေါ်) / overhead လမ်း canyon / shop front (mailbox + hydrant + newspaper-box + lamp) /
  လမ်းပေါ် (truck + cab + bus parking တန်း + tenement facades) — buildings မျက်နှာလမ်းဘက်မှန် /
  z-fight မရှိ / မြေနှင့် ကပ်ကပ် (−0.02 sink) ✓

### မင်းဘက်မှာ

v48 zip ဖြန့် → import → Run — ဆိုင်တံခါးပြင်ပ လမ်းမှာ NYC မြို့ပြအချောထည် မြင်ရပါမယ်
(တံခါးထွက်ပြီး လမ်းဘေးလှည့်ကြည့်ပါ — ကား parking တန်း / street props / မျှတာ skyline)။
Draw calls 205→77 သာသာကျသဖြင့် ဖုန်း FPS လည်း v47 ထက် ပိုသာသင့်သည်။
Kit ထဲမှာ ကျန်ရှိသေးသော parts (82 မှာ 56) — လမ်းလျှောက်လူပုံများ / subway-entrance /
curbside-dining-shed စသည် ထပ်ထည့်ချင်ပါက `scripts/glb_city_merge.py` ရဲ့ PLACEMENTS
စာရင်းထဲ ထည့်ပြီး merge ပြန်လုပ်လို့ရသည် (pipeline အပြည့်အစုံ ပြန်သုံးနိုင်)။

## ၄၉။ City Blueprint Layout 64×70 — ပုံကြမ်းအတိုင်း မြို့ပြပြန်စီ (v49)

v48 မြို့ပြ (ရှေ့လမ်း ၁ သွယ် + တန်း ၂ တန်း) ကို **ပုံကြမ်းအသစ်** အတိုင်း ပြန်စီသည် —
မြို့နယ် **x −32..32 (64m) × z −52..18 (70m)** သုံးပိုင်း ခွဲသည် (ဆိုင် CSG build
မရွှေ့ဘဲ ပတ်ပြီး စီ — spawn/navmesh/door စနစ်များ မထိခိုက်)။

**၁။ အပေါ်ပိုင်း City Block (နောက်လမ်း + B1/B2)**
- **နောက်လမ်း (RoadBack)** — z −52..−46 (၆ မီတာ)၊ dashed center line 12 ခု၊ တောင်ဘက်
  ပလက်ဖောင်း (SideN) + မီးတိုင် ၄ တိုင် + traffic-light ၂ တိုင် + manhole။
- **B1** — one-storey-shop-row (x −19..−7) / **B2** — narrow-walk-up (8.5..12.5) +
  brick-tenement (12.5..20.5) — လမ်းမျက်နှာမူ (front z −44)၊ အဆောက်အအုံကြားသစ်ပင် ၂ ပင် +
  ထောင့်များတွင် props စုံ။ အနောက်ဘက် **walkway (SideN2)** — B1/B2 နောက်ကျော ပလက်ဖောင်း။

**၂။ အလယ်ပိုင်း Restaurant Zone (ဆိုင် + Parking + ဝင်ပေါက်)**
- **ဆိုင်** — နေရာအတိအကျ မပြောင်း (z −7.2..3.2၊ တံခါး တောင်ဘက်)။ အလယ်ဗလာ
  မြေကမ္ဘာ (grass plaza)။
- **Parking Lot ၂ ခု** (LotW x −26..−8 / LotE x 8..26၊ z −16..2) — asphalt + အဖြူ
  **stall divider ၈ ကြောင်း** (mesh_park) + **ကား ၇ စီး** — အနောက်: yellow-cab ×2 +
  delivery-truck (stall) + city-bus (parallel) / အရှေ့: yellow-cab ×2 (stall) +
  yellow-cab (parallel)။
- **Entrance Path** (x −7..7၊ z 3.2..6) — ဆိုင်တံခါးမှ ရှေ့လမ်းမအထိ **concrete ဝင်ပေါက်
  လမ်းကြောင်း** (DoorPath + SideS_W/E ပလက်ဖောင်းနှင့် ဆက်သည်)။ လမ်းဘေး hot-dog cart /
  newsstand / mailbox / globe-lamp / hydrant / newspaper-box / outdoor စားပွဲများ။
- ဘေးနား edges — lamp / tree / bench / trash တန်းများ (x ±29.5 ဝန်းကျင်)။

**၃။ အောက်ပိုင်း City Block (ရှေ့လမ်း + B3/B4)**
- **ရှေ့လမ်း (RoadFront)** — z 6..12 (၆ မီတာ)၊ dashed line 12 ခု၊ manhole ၁ ခု၊
  traffic-light ၂ တိုင် — **Player စတင်ရာလမ်း** (Story Mode အတိုင်း)။
- **B3** — brownstone-row-house (x −17..−9) / **B4** — one-storey-shop-row (7..19) —
  လမ်းမျက်နှာမူ (front z 12.1)၊ ကြားထဲ trees + bench + lamp။

**၄။ မြို့နယ်အပြင် Skyline (ခြုံငုံမြင်ကွင်း)**
- မြောက်ဘက် — office-tower (x −20) / art-deco-setback-tower (0) / postwar-slab (20)
  (နောက်လမ်း ကျော်တော့) / အနောက်-အရှေ့ — prewar-apartment-house ×2 (x ±38.4)။
- အမိုင်းပေါ် — water-tower (tenement) + AC unit ×2 (brownstone / office)။

**နည်းပညာမှတ်ချက်** — PLACEMENTS 39→**64** (tris 49k→**67,410**)၊ merge GLB 5.2MB၊
**draw calls 61 မပြောင်း** (material merge)။ CK_ collision proxies 34→**59**
(buildings/lamps/trees/cars အပြည့်အစုံ — lamp/TL/globe/tree ပြားသော pole-only sizes)။
Ground 64×70→**88×88** (skyline မြေကြီး ချဲ့)။ City grounds အသစ် 9 ခု (RoadBack/
RoadFront/SideN/SideN2/SideS_W/SideS_E/EntrancePath/LotW/LotE) + RoadDash 24 ခု။
**SCENE_CHECK=PASS** (boxes 246 / collidable 175 / spawn path ၃ ကြောင်း OK)။
နေရာများ — `scripts/glb_city_merge.py` PLACEMENTS (x, z, yaw, y_base) တွင် ပြင်နိုင်သည်။
