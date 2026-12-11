# Restaurant Sim 3D — v50 Core Loop (Gameplay Loop ချိတ်ဆက်မှု မှတ်စုများ)

v49 (BUILD v49) အခြေခံပေါ်မှာ **gameplay_loop.zip** ရဲ့ Core Loop —
`Spawn → ခုံထိုင် → Order Bubble → ချက် → Serve → ငွေ → ခုံလွတ် → နောက် Customer`
— ကို ချိတ်ဆက်ထည့်သွင်းထားတဲ့ build ပါ။ ( BUILD v50-LOOP, 2026-12-05 )

## Core Loop အလုပ်လုပ်ပုံ (ဖွင့်ပြီးရင် စမ်းပုံ)

1. ဂိမ်းစတင် → **FOR SALE ဆိုင်းဘုတ်** ဆီသွာပြီး ဆိုင်ဝယ် (5,000 ks) —
   **ဆိုင်ထဲ ဗလာ** (v50.4 — ပစ္စည်း အားလုံး ဝယ်ပြီးမှ ပေါ်မည်)
2. **SHOP ခလုတ်** → Stove + Pot (1,500) / Table set (1,000) / Meat basket (500) ဝယ် —
   **Table set ဝယ်မှ စားပွဲနဲ့ထိုင်ခုံများ ဆိုင်ထဲ သပ်ရပ်စွာ ချမည်**
3. တံခါးဘေး **CLOSED ဆိုင်းဘုတ်** နှိပ် → ဆိုင်ဖွင့် (OPEN)
4. **၂ စက္ကန့်အတွင်း ဖောက်သည် ဝင်လာမယ်** — ကောင်တာမှာ မရပ်တော့ဘဲ
   **လွတ်သော စားပွဲဆီ တန်းလမ်းလျှောက်ပြီး ထိုင်မယ်**
5. ထိုင်ပြီး 0.5–1.0 စက္ကန့်မှာ — **ခေါင်းပေါ်မှာ Order Bubble** (စားစရာ **Icon +
   မြန်မာအမည် + စျေးနှုန်း**) ပေါ်လာမယ် (Billboard ON — ဘယ်ဘက်ကကြည့်ကြည့် မြင်ရမယ်;
   **လူခေါင်းအရွယ် card 0.512m** — screen မဖုံးအောင် ညှိပြီးသား)
6. မီးဖိုး (ဒယ်အိုး) ကို ချိန်ပြီး **E နှိပ်ပါ** (လက်ဗလာ) — စောင့်နေတဲ့ order ကို
   အလိုအလျောက်ရွေးချက်မယ် (progress bar ပြမယ်)
7. ချက်ပြီး — ဒယ်အိုးထဲမှာ **dish** (ပန်းကန်/ခွက် + အစားအရောင်) ပေါ်လာမယ် →
   ကောက်ယူပြီး ထိုင်နေတဲ့ ဖောက်သည်ကို ချိန် → **E = Serve**
8. dish မှန်ရင် — bubble **"Thank you!"** → စားပြီး **ငွေတက်** (dish စျေး —
   ညာအပေါ် HUD Money မှာ မြင်ရမယ်) → ထွက်သွား → **ခုံပြန်လွတ်ပြီး
   နောက် Customer ၂ စက္ကန့်အတွင်း ဆက်ဝင်လာမယ်**
9. မှားတဲ့ dish serve လုပ်ရင် — bubble **"Wrong dish!"** (အနီ + shake) ပြပြီး
   မလက်ခံပါ — dish ကို ကြမ်းပြင်ပေါ် ပစ်ချမယ် (ပြန်ကောက်လို့ရသည်)

## Menu (စားစရာ ၃ မျိုး — gameplay_loop package အတိုင်း)

| id | Bubble အမည် | စျေး | ချက်ချိန် |
|---|---|---|---|
| fried_rice | ထမင်းကြော် | 100 ks | 3.0s |
| grilled_chicken | ကြက်ကင် | 150 ks | 4.0s |
| orange_juice | သံပုရာရည် | 60 ks | 1.5s |

## ဖိုင်ပြောင်းလဲမှုများ

**အသစ်ထည့်သော ဖိုင်များ**
- `scripts/menu_data.gd` — menu ၃ မျိုး + dish ရုပ်ပုံ တည်ဆောက်ပေးသော factory
  (package ရဲ့ autoload အစား — v49 ပုံစံ `preload` + `static func` နဲ့ ရေးထားသည်)
- `scripts/order_bubble.gd` + `scenes/order_bubble.tscn` — ခေါင်းပေါ် Bubble
  (package မှ ယူပြီး v49 မြန်မာ font — Noto Sans Myanmar — ချထားပြီး)
- `scripts/dish_item.gd` + `scenes/dish_item.tscn` — ချက်ပြီး dish (Pickable —
  ကောက်ယူ/serve လုပ်နိုင်; `dish_id` ဖြင့် order နဲ့ ကိုက်စစ်သည်)
- `icons/` — bubble_bg / fried_rice / grilled_chicken / orange_juice (package မှ)

**ပြင်ဆင်သော ဖိုင်များ (v49 စနစ်များ မပျက်အောင် ထိန်းထားသည်)**
- `scripts/customer.gd` — state machine ကို Core Loop ပြောင်း: ခုံဆီ တန်းသွားထိုင် →
  bubble ပြ (patience timer မရှိ — စားစရာရောက်မချင်း စောင့်သည်) → dish_id တူမှ
  လက်ခံ → စားပြီး dish စျေး ပေးသည်။ (sit tween / navmesh / အဝတ်အရောင် ကျပန်း —
  v49 ပုံစံ အတိအကျ ပြန်သုံးထားသည်)
- `scripts/customer_manager.gd` — spawn မလုပ်မီ **လွတ်သော စားပွဲရှိမှ** ခေါ်သည်;
  ဖောက်သည်ထွက်လျှင် ခုံလွှတ်ပြီး **၂ စက္ကန့်အတွင်း နောက်သူ ခေါ်သည်**။
  (navmesh / Table2-3-4 upgrade / အသားပြန်ဖြည့် — v49 အတိုင်း အလုပ်လုပ်ဆဲ)
- `scripts/stove.gd` — အသစ်: **လက်ဗလာ + E = စောင့်နေသော order ချက်** (v49
  progress bar ပြန်သုံး) → dish ဒယ်အိုးထဲ ပေါ်။ **v49 အသားချက်ပုံစံ (ဒယ်အိုးထဲ
  အသားစိမ်းထည့်ချက်) — လုံးဝ မပျက် ဆက်အလုပ်လုပ်သည်** (ဒယ်အိုးထဲ တစ်ခုတည်း
  ချက်ရသလို menu ချက်လည်း တစ်ခါတစ်လေ ချက်ရသည်)
- `scripts/player.gd` — အသစ်: လက်ဗလာ + station ချိန်လျှင် `interact_empty()` ခေါ် +
  "Cook Order" hint + Grab ခလုတ် တောက်မှု။ (Pick/Drop/Story interact — မပြောင်းလဲ)
- `scenes/customer.tscn` — OrderBubble Label3D အစား order_bubble.tscn instance
  (scale 1.0 — အရွယ်အစားက order_bubble.tscn ထဲမှာ ညှိပြီးသား); NavAgent
  `path_desired_distance` 0.5 → 0.15 (v50.2 — လမ်း point ကို အနီးကပ်လိုက်သွားအောင်)
- `scenes/player.tscn` — BuildTag text ကို "BUILD v50-LOOP (2026-12-05)" ပြောင်း

**v50.2 — ဖောက်သည် ဝင်/ထွက် တံခါးလမ်းကြောင်း (နံရံဖြတ်မဝင်အောင်)** —
အရင် build မှာ ဖောက်သည် ဆိုင်နံရံကို ဖြတ်ဝင်သည်။ အကြောင်းရင်း ၃ ခု တွေ့ပြီး
ပြင်ထားသည် —

1. **navmesh grid raycast** — `_cell_walkable` က y 1.6 မှ အောက် cast လုပ်ရာ
   နံရံ/မှန် (y 0..3 slab) အတွင်းမှ စတင်လို့ နံရံ bottom face (y≈0) ထိမိသည် →
   နံရံ cells walkable ဖြစ်သည်။ ပြင်ဆင် — ရှေ့နံရံ slab (z 3.0..3.2) + ဘယ်/ညာ
   နံရံ slabs ကို plane အတိအကျ ပိတ်သည် (`_wall_plane_block`) — တံခါးဝ gap
   (x 1.9..3.1) ထဲက cells သာ ဖွင့်သည် (GlassWin များလည်း ဒီ plane ထဲ ပါ)။
2. **edge connection bridge** — Godot `edge_connection_margin` (default 1.0m) ကြောင့်
   ပိတ်ထားသော cell ကျော် synthetic edge များ ချိတ်သည် → funnel path က တံခါးဘေး
   နံရံထောင့်ကို ဖြတ်သည်။ ပြင်ဆင် — margin 0.05 သို့ လျှော့ (`_build_navmesh`)။
3. **navmesh build timing** — physics-frame callback ထဲ build+force_update လုပ်လျှင်
   map sync ပျက်ပြီး map အလွတ်ကျန်သည် (path မရ → straight-line fallback)။
   ပြင်ဆင် — build ကို idle (process frame) context ထဲ ရွှေ့သည် (`_startup`)။

ထို့ပြင် ဝင်/ထွက်လမ်းကို **တံခါးအလယ် waypoints** (DOOR_WP_OUT 2.5,3.6 →
DOOR_WP_IN 2.5,2.7) မှတဆင့် ညွှန်သည် (customer.gd `_walk_via`) — ဖောက်သည်
တံခါးဝ အလယ်ကနေ သဘာဝကျကျ ဝင်ပြီး ထွက်ရာမှာလည်း တံခါးဘက်ကနေ ထွက်သည်။
Core Loop အားလုံး (bubble/ချက်/serve/ငွေ/ခုံလွှား) — မပြောင်းလဲပါ။

**v50.3 — ဖောက်သည် တစ်ပြိုင်နက် ၃ ယောက်** —

- `customer_manager.gd` — `max_customers` 2 → **3** + `MAX_CONCURRENT := 3`
  **hard cap** — `spawn_customer()` မှာ `mini(max_customers, MAX_CONCURRENT)`
  clamp ဖြင့် စစ်သည် (extra_table / marketing upgrade များ `max_customers`
  ကို ထပ်တိုးစေကာမူ ဆိုင်ထဲ တစ်ပြိုင်နက် **၃ ယောက်အထိသာ** ဝင်လာစေသည်)။
- ခုံ reserve စနစ် (v49 မှ ရှိပြီးသား) — `pick_eat_spot()` က `_reserved`
  dictionary ဖြင့် spot တစ်ခုကို ဖောက်သည်တစ်ယောက်စီ သီးသန့် ချန်ထားသည်
  (နှစ်ယောက် တစ်ခုတည်း မထိုင်ရ) — `release_spot()` က ထွက်သွားမှ ပြန်လွှတ်ပြီး
  spawn timer ၂ စက္ကန့်အတွင်း နောက်သူ ခေါ်သည် — v50.3 မှာ ၃ ယောက်အတွက်
  စမ်းသပ် အတည်ပြုပြီးသား။
- Upgrade/Story/Supply — **မထိခိုက်ပါ** — extra_table (Table2/3 ဖွင့် + navmesh
  ပြန်တည်), marketing (spawn 8s→4s), fast_stove — အားလုံး အလုပ်တူ; story
  ဆိုင်ဖွင့်/ပိတ် (`set_shop_open`) gating လည်း မပျက် (ပိတ်ချိန် spawn မလုပ်)။
- Stove order queue — ဖောက်သည် ၃ ယောက်စလုံး ORDERING ဖြစ်နေလျှင်
  `_find_waiting_customer()` က တစ်ယောက်ချင်း ရွေးပြီး serve လုပ်သည် —
  serve ပြီးတိုင်း နောက်တစ်ယောက် ရွေး (probe ဖြင့် အတည်ပြု)။ ငွေရှင်း —
  ဖောက်သည်တစ်ယောက်စီရဲ့ dish စျေးဖြင့် `customer_paid()` (economy.gd)။

**မထိထားသော အဓိကစနစ်များ** — story.gd (phase ၁-၄), economy.gd, shop_hud.gd,
supply.gd, fridge.gd, coffee_machine.gd, plate_station.gd, cookable.gd,
virtual_joystick.gd, main.tscn (node ဖွဲ့စည်းမှု/script ချိတ်ဆက်မှု အားလုံး)။

## စမ်းသပ်မှု (headless Godot 4.5-stable — အလိုအလျောက်)

`godot --headless --path . res://test_loop_runner.tscn` — main.tscn အပြည့်အစုံ
instance လုပ်ပြီး Story ဝယ်ယူ → ဆိုင်ဖွင့် → ဖောက်သည် ခုံထိုင် → bubble (icon/အမည်/စျေး) →
stove ချက် → dish ပေါ် → မှားတဲ့ပစ္စည်း ငြင်း → မှန်တဲ့ dish serve → **ငွေ အတိအကျ တက်** →
ဖောက်သည် ထွက် → **ခုံလွတ်/နောက်သူ ဝင်လာ** — စစ်ဆေးချက် **၃၁ ခုလုံး PASS**။

v50.2 — **ဝင်/ထွက် လမ်း probe** — spawn spot တိုင်း × eat spot တိုင်း nav path
(တံခါး waypoint legs) + လက်တွေ့ walk sampling (ဝင် ၄၆၈ မှတ် / ထွက် မှတ်များ) —
နံရံ slab (z 3.0..3.2) အတွင်း တံခါးပြင်ပ ဖြတ်မှု **လုံးဝ မရှိ** + တံခါးဝ crossing
(x ≈ 2.0–2.9 အတွင်း) + Core Loop (bubble/ငွေ) — **စစ်ဆေးချက် ၅၀ လုံး PASS**။

v50.3 — **ဖောက်သည် ၃ ယောက် probe** — upgrade လမ်းကြောင်းဖြင့် ခုံ ၃ ခု ဖွင့်
(table_kit + extra_table ×2 — max_customers 5 → hard cap 3) → spawn ၃ ယောက် →
ခုံ ၃ ခု ကွဲပြား / _reserved=3 / ၄ယောက်မြောက် spawn မရ → ၃ယောက်လုံး တံခါးဝကနေ
ဝင် (sampling bad=0, crossing ✓) → bubble ၃ ခု (အမည်/စျေး/meal_price ကိုက်) →
stove queue တစ်ယောက်ချင်း (ထပ်မကောက်) → ထွက် (sampling bad=0) → **ငွေ dish
စျေးပေါင်းလဒ် အတိအကျ** → ခုံလွတ် → နောက်သူဝင် → ဆိုင်ပိတ် spawn ရပ် /
ဖွင့် ပြန်စ — **စစ်ဆေးချက် ၄၈ လုံး PASS**။
(test ဖိုင်များ ဒီ zip ထဲ မပါဝင်ပါ)

**v50.3b — ခုံပေါ် အတိအကျ ထိုင်မှု (floating customer ပြင်ဆင်)** — preview
ပုံထဲ ဖောက်သည် တစ်ယောက် ခုံမရှိဘဲ လေထဲထိုင်နေသလို မြင်ရခြင်းကို စစ်ဆေးခဲ့သည် —

- **အကြောင်းရင်း** — probe (test script) က `story.essentials["table_kit"]` ကို
  dictionary တိုက်ရိုက် set လုပ်ခဲ့လို့ Table1 set ၏ **GLB visual**
  (Table1_Model + Chair1_Model) reveal မချန်ခဲ့ပါ → spot0 ဖောက်သည် ခုံ/စားပွဲ
  မမြင်ရသော နေရာမှာ ထိုင်ခဲ့သည်။ **ဂိမ်း code မှားမရှိပါ** — spot config
  (spot2 → Chair5 (-0.3, 2.45) → Table3 (-0.3, 1.6)) လည်း မှန်ပြီးသား;
  ဂိမ်းထဲမှာ `story.buy_item("table_kit")` က HIDDEN_NODES reveal +
  navmesh rebuild အပြည့်အစုံ လုပ်ပေးသည်။
- **ပြင်ဆင်ချက်** — probe ကို တကယ့် ဝယ်ယူမှု လမ်းကြောင်း
  (`story.buy_item("table_kit")` + `_on_upgrade_bought("extra_table")`) ဖြင့်
  သာ ခုံဖွင့်အောင် ပြင်သည်; ဂိမ်း script များ **မပြောင်းလဲပါ**။
- **check အသစ်များ** — (၁) ခုံ set GLB model များ မြင်ရမှု (Table1_Model +
  Chair1_Model / Chair3_Model + Chair5_Model), (၂) ထိုင်ရာ
  `global_position == chair_pos` အတိအကျ (sit tween ပြီး — ORDERING ရောက်မှ),
  (၃) ဖောက်သည်တိုင်း မြင်ရသော ခုံ GLB model ပေါ် ထိုင်မှု — အားလုံး PASS။
- Core Loop / တံခါးဝ ဝင်ထွက် / MAX_CONCURRENT=3 — probe ၄၈ လုံး ထပ် PASS
  (မပြောင်းလဲပါ)။

**v50.3c — တံခါး အပေါ်ဘက် gap ပြင်ဆင် (door fit)** — တံခါးပိတ်ချိန် door
leaf အပေါ်နဲ့ lintel CSG (WallFrontHeader / WallFrontHeaderOut — တံခါးပေါက်
အပေါ်ဘက် နံရံ) ကြားမှာ gap (လောင်းဒ် ဟနေတာ) မြင်ရခြင်းကို ပြင်သည် —

- **တိုင်းတာချက်** — door opening = x 1.9..3.1, အမြင့် 2.2 (lintel bottom y
  2.2)။ shop-door-leaf.glb (DoorModel, scale y 1.052) ရဲ့ leaf top = **y
  2.131** → အပေါ်ဘက် **gap 0.069m (≈7cm)** + ညာဘက် sliver 0.012m ကျန်။
- **ပြင်ဆင်ချက်** (main.tscn DoorModel တစ်နေရာတည်း) — scale y 1.052 →
  **1.086** (leaf top = 2.026×1.086 = **2.200** — lintel နဲ့ အတိအကျ ကပ်;
  မြေပြင် 0.011 မပြောင်း) + position x 0.594 → **0.606** (ညာဘက် edge = x
  3.100 flush; ဘယ်ဘက် hinge overlap 0.004 မပြောင်း)။ Animation / collision
  (DoorPivot rotation, DoorColl) **မပြောင်းလဲပါ** — leaf visual သာ။
- **probe_door** — leaf global AABB စစ်ဆေး (top=2.200 gap −0.0002 / bottom=
  0.011 / left=1.896 / right=3.100 — ALL PASS) + ပိတ် → ဖွင့် (1.9 rad ✓) →
  ပြန်ပိတ် (0.000 ✓ fit တူ ✓) screenshots။ probe_multi ၄၈ လုံး ထပ် PASS —
  ဝင်/ထွက် walk path မပျက်။

**v50.3d — နံရံ / Texture audit (အားလုံး စစ်ဆေး)** — ဆိုင် နံရံ/အမြိုက်/
မျက်နှာကြမ်း/texture အားလုံး စစ်ဆေးခြင်း —

- **Geometry audit** (CSGBox3D ၂၄၄ ခု parse) — wall plane ၁၀ ခု (front/back/
  left/right inner+outer, floor, ceiling) coverage တွက် — **hole မရှိ** ✓;
  structural collision အားလုံး ON ✓; coplanar z-fight candidates အားလုံးက
  occluded/back-face များ (မြင်ရန် မဖြစ်နိုင်) ✓
- **Bug တွေ့ပြင် — SK_FrontL/R (ရှေ့နံရံ skirting trim)** — နံရံ slab
  (z 3.0..3.1) အတွင်း နစ်နေ (z 3.03..3.07) → လုံးဝ မမြင်ရခဲ့သည် (ဘယ်/ညာ/
  နောက် skirting များကတော့ မြင်ရ)။ z 3.05 → **2.97** ရွှေ့ပြီး အလျား တိုး
  (L: 5.9 → 7.87, x −5.97..1.9; R: 0.9 → 2.87, x 3.1..5.97 — ထောင့်
  SK_Left/SK_Right အရောက် အဆက်အစပ် ပြည့်စုံ)။ collision မပါ (decor) —
  gameplay မထိ။
- **GLB texture — colormap.png ERROR ၈ ခု အန္တရာယ်မရှိ** — burger/cake/cup/
  hot-dog/pizza/plate/turkey/wholer-ham များ import လုပ်ရင် ပေါ်သော
  `Textures/colormap.png` missing error များက **unused external reference**
  သာ (model များက embedded texture = image index 1 ကို သုံးပြီး external
  file ကို ဘယ် material မှ မသုံး — `used_by_materials=[1]` အတည်ပြုချက်) —
  model texture များ မှန်ကန်စွာ ပေါ်သည်။
- **Visual audit** — ထောင့် ၁၂ ထောင့် screenshot (facade/interior/floor/
  walls/ceiling/skirting/window) — hole / missing texture / z-fight /
  texture ဆွဲငင်မှု မတွေ့ ✓; GLB city/food model အရောင်များ မှန် ✓
- probe_multi ၄၈ လုံး ထပ် PASS ✓

**v50.4 — ဆိုင်ပစ္စည်း စည်းမျဉ်း (ဗလာဆိုင် → Table set ဝယ်မှ ချ)** — ဆိုင်
ဝယ်တဲ့အခါ အတု စားပွဲ/ထိုင်ခုံ ဖယ်ရှား + SHOP မှာ ဝယ်မှ သပ်ရပ်စွာ ချ —

- **အတုပစ္စည်း (placeholder) ဖြစ်နေတာ တွေ့ရှိ** — FOR SALE အချိန်ကတည်းက
  မြင်ရနေသော ပစ္စည်းများ — **Table5/6_Model + ChairN1-4_Model** (bistro
  စားပွဲ ၂ + ခုံ ၄ — story hide list မှာ မပါထားသည်), **CommTop/LegW/LegE +
  Stool1-4** (ကွမ်တောင်းစာပွဲ), **StoolB1-3** (ဘားစတူးလ်) — runtime scan
  (probe_who) + screenshots နဲ့ အတည်ပြု
- **ပြင်ဆင်ချက်** — (၁) `HIDDEN_NODES["table_kit"]` ထဲ CommTable +
  Stool1-4 + StoolB1-3 ထည့် → **Table set (1,000 ks) ဝယ်မှ** Table1 set +
  ထိုင်ခုံများ တစ်ပြိုင်နက် ချမည် (၂) `TABLE_SETS` ထဲ bistro stage ၂ ခု ထည့်
  (Table5+ChairN1/2 → stage 3, Table6+ChairN3/4 → stage 4) — **Table+1
  upgrade (300 ks)** နဲ့သာ ချမည် (အရင်က FOR SALE ကတည်းက အခမဲ့ ပေါ်နေသည်)
  (၃) `customer_manager.gd` — eat_spots ၅ ခု (bistro spot ၂ ခု ပါ),
  spot_chairs/spot_tables bistro မြေပုံ, `_spot_enabled(3)/(4)` =
  extra_tables ≥3/≥4 — stage 3/4 ဝယ်လျှင်ဖောက်သည် ထိုင်နိုင်သည်
  (MAX_CONCURRENT=3 hard cap အတိုင်း တစ်ပြိုင်နက် ၃ ယောက်သာ)
- **အခြေအနေ ၄ မျိုး verify** — FOR SALE ဗလာ ✓ / ဆိုင်ဝယ်ပြီး ဗလာ ✓ /
  Table set ဝယ်ပြီး = Table1 + ခုံ/စတူးလ်များ ✓ / Table+1 ×၄ = Table2/3/5/6
  အားလုံး ✓ — `furnish_sheet.jpg` (ငွေ 10,000 → 5,000 → 2,000 မှန်)
- probe_state **86 PASS** (FURNISHING) + probe_multi **ALL PASS**
  (regression) ✓

**v50.5 — ရေခဲသေတ္တာ အလင်း leak ပြင်** — တံခါး ဖွင့်လျှင် အလင်းက
cabinet နောက်/ဘေးကနေ နံရံအထိ ထိုးထွက်နေ (နံရံပေါ် အလင်း halo) —

- **အရင်းခံ** — `Shop/Fridge/InsideLight` OmniLight — `light_energy = 2.4`
  (တောင်းပြီးမြင်သည်) + **shadow_enabled မရှိ** → fridge GLB cabinet ကို
  အလင်း ဖြတ်ဝင်ပြီး နံရံ/ပတ်ပတ်လည် ထိုးထွက်သည်
- **ပြင်ဆင်** — `shadow_enabled = true` (cabinet က အလင်းကို ပိတ် —
  ဖွင့်ထားသော တံခါး ပြတ်ကနေသာ ထွက်မည်) + energy 2.4 → **1.15** +
  range 0.9 → **0.85** (သင့်တင့်သော အလင်း — အလင်း အရမ်းမများ)
- **Verify** — GL screenshots ၃ မြင်ကွင်း (kitchen nook wide / close-up /
  ဆိုင်ကြမ်းပြင်ကနေ nook gap ကနေ) — **နံရံ halo ပျောက်** + အတွင်းပိုင်း
  လင်းမြင်ရ (သင်းပါ / အသား slots မြင်ရ) ✓ — `fridge_fix_sheet.jpg`
- probe_multi **ALL PASS** + probe_state **86 PASS** (regression) ✓

**v50.6 — HD Upgrade Phase 1-2 — HD refrigerator.glb swap** (user upload
`refrigerator.glb` — HD fridge အစားထိုး) —

- **Audit** (scripts/audit_hd_fridge.py) — 10,952 tri (အရင် 344 → **x31.8**),
  PBR textures 9 ခု အားလုံး **2048×2048** (basecolor+normal+metalRough —
  body/door_freezer/door_main 3 sets), bounds 0.60w×**1.50h**×0.70d m (Y-up,
  base y=0), extensions မရှိ (Draco/KTX2 မရှိ — Godot default import OK)
- **Node structure** — refrigerator_body / refrigerator_door_freezer /
  refrigerator_door_main (hinge **ညာဘက် +x**, pivot t=[0.29,0,0.26]) —
  door logic ချိတ်ရလွယ်
- **Swap** — `assets/models/refrigerator_hd.glb` (ExtResource 211 path
  ပြောင်း) + FridgeModel `scale 1.267` (1.5→1.9m — အရင် cabinet အမြင့်
  တူညီအောင်) + `fridge.gd` — HD door names ဦးစားပေး ရှာ (မတွေ့လျှင်
  အရင် names fallback/rollback) + `_open_rot` sign (HD hinge ညာ →
  **+1.9**, အရင် -1.9)
- **Slots ပြန်ညှိ** (geometry measurement — scripts/measure_hd_shelves.py —
  shelf faces normal.y>0.9 cluster) — shelf world Y 0.354/0.521/0.901/1.376,
  cavity x -4.97..-4.33, z -6.65..-5.95 → Slot1-4 y 0.53/0.91,
  x -4.85/-4.45 (အရင် x -4.29 က cavity ပြင်ပ) — **burger 4 ခု ထားပြီး
  shelf ပေါ် အတိအကျ ထိုင်တာ မြင်ရ** (hd_fridge_items_zoom.jpg)
- **Verify** — standalone render (hd_fridge_sheet.jpg) + in-game 3 angles
  (hd_fridge_ingame_sheet.jpg — nook/(close)/ဆိုင်ကြမ်းပြင်) — v50.5 light
  shadow သည် HD mesh နဲ့လည်း leak မရှိ ✓, အတွင်း လင်း ✓, door swing မှန် ✓
- probe_multi **ALL PASS** (47) + probe_state **86 PASS** (regression) ✓

**v50.7 — HD Upgrade Phase 2 — HD door.glb swap + Player ထစ်တာ ပြင်**
(user upload `door.glb` — HD shop door အစားထိုး + movement smoothness) —

- **Door audit** — 10,364 tri (အရင် leaf 398), PBR textures 6 ခု 2048×2048
  (door_body frame + door_leaf sets), bounds 1.01w×2.07h×0.20d, node
  `door_body` (frame) + `door_leaf` (hinge ဘယ်ဘက် t=[-0.43,0,0.03]),
  leaf မှာ brass handle ပါပြီးသား, Draco/KTX2 မရှိ ✓
- **Swap** — ExtResource 213 → `door_hd.glb`; `DoorModelHD` ကို **Shop အောက်
  တည်ငြိမ်** (frame မလည်) position (2.5, 0, 3.055) scale (1.188, 1.024, 1)
  — opening 1.2×2.12 ဖြည့်အောင်; `DoorPivot` → (1.989, 0, 3.055) (leaf hinge
  အတိအကျ) + `Door` CSG/`DoorColl` shape → leaf အရွယ် (1.06×2.12) — collision
  နဲ့ visual leaf တစ်ပြိုင်တည်း လည်; old HandleModel Out/In ဖယ် (leaf handle
  ပါပြီးသား); `story.gd` — `_door_leaf_hd` ထည့် + pivot tween နဲ့ **parallel**
  လှည့် (frame တည်ရှိ၊ leaf လည် — collision နဲ့ တစ်ပြိုင်)
- **Player ထစ်တာ** — baseline snag-walk probe (probe_walk) — `fridge_side`
  **ratio 0.00** တွေ့ (invisible fridge Body box 0.98 wide — HD model 0.76
  နဲ့ မကိုက် — box edge က model ထက် 11cm ထွက်နေ → capsule ဖမ်း) +
  waypoint တချို့ ကပ်ပတ်လမ်းမှား (Cupboard က တကယ့် furniture)
- **ပြင်ဆင်** — fridge `Body` → (0.78, 1.92, 0.72) at (-4.65, 0.95, -6.28)
  (HD model နဲ့ ကိုက်); `player.gd` — `floor_snap_length = 0.4` +
  `wall_min_slide_angle = 0.02` (နားရင်း ဖြတ်လျှင် လျှောချော);
  `project.godot` — `3d/physics_engine = "Jolt Physics"` (Godot 4.5 built-in
  အဆင့်မြင့် engine — collision response တည်ငြိမ်); physics_interpolation
  ON ပြီးသား ✓
- **Verify** — walk probe 6 segments အားလုံး **ratio 1.00** (ထစ်မှု သုည);
  door in-game shots (closed/open အပြင်+အတွင်း) — HD frame/leaf PBR မြင်ရ ✓
- probe_multi **ALL PASS** (47) + probe_state **86 PASS** (Jolt ဖြင့်) ✓

**v50.8 — HD Upgrade Phase 3 — grab3d.com တိုက်ရိုက် ဒေါင်းလုပ် + CoffeeMachine HD swap**
(user မေး — grab3d.com မှ တိုက်ရိုက် ဒေါင်းလုပ် + ထည့်သွင်း ရ/မရ) —

- **အဖြေ — ရပါတယ်** — sandbox ထဲ curl နဲ့ grab3d.com တိုက်ရိုက် ရောက် (HTTP 200);
  CC0-1.0 license (sign-up/fees မလို, commercial ရ), GLB direct download pattern
  `https://grab3d.com/dl/<slug>/<slug>.glb`; HD tier (252) ထဲ kitchen/restaurant
  model မရှိ (characters/animals အများစု) — ဒါပေမယ့် Lightweight tier တောင်
  PBR 2048×2048 textures ပါ (fridge/door လိုပဲ) + poly နည်း (mobile ဖြစ်)
- **ရွေးချယ်မှု** — cozy-kitchen-food kit (51 models) ထဲက
  `coffee-machine` (16,552 tri, PBR 6× 2048², bounds 0.25×0.34×0.40,
  nodes body+portafilter, Draco မရှိ ✓) — Download/audit/render probe အားလုံး အဆင်ပြေ
- **Swap** — `assets/models/coffee-machine.glb` (ext 215) + `Shop/CoffeeMachine/Model`
  instance at (3.55, 0.98, -6.66) scale 1.4 (counter top ပေါ် ထိုင်, front +z ✓);
  旧 CSG visuals (Top/Panel/Button/SpoutArm/Spout) ဖယ်; `Body` CSG → invisible
  collider (0.36×0.48×0.56) + **`metadata/coll_only = true`** (v47 — ဝယ်ပြီး
  reveal မှာ visual မပြန်ဖွင့်ရအောင် — GLB က visual); script `$Tray`/`$PourSound`
  မထိခြင်း (brew logic အတိုင်း)
- **Verify** — in-game shot: counter/shelf/hood reveal နဲ့ machine ထိုင်တာ
  မြင်ရ (g3d_coffee_ingame.png) ✓; walk 6/6 ratio 1.00 + probe_state ALL PASS +
  probe_multi ALL PASS ✓
- **ကျန် candidates** (user ဆုံးဖြတ်ရန်) — `kitchen-cabinet` (glass display
  cabinet 0.84×0.72×0.40 — Cupboard 2m အစား မလိုက်; counter ပေါ် decor), 
  `cafe-table` (0.62⌀×0.81 — croissant ပူးတွဲပါ — decor), microwave/dishwasher/
  toaster/blender/dish-rack စသည် (kitchen props)

**v50.9 — grab3d HD KitchenCounter swap + CoffeeMachine Core Loop စတင်**
(user — "Counter model ရှာထည့် + ကော်ဖီစက် အလုပ်လုပ်အောင်လုပ်") —

- **Counter HD swap** — grab3d `kitchen-counter` (19,620 tri, PBR 9× 2048²,
  0.82×1.25×0.65 — top ပေါ် cutting board + utensil pot baked) —
  `assets/models/kitchen-counter.glb` (ext 216) + **3 instances**
  `Shop/CounterGLB1/2/3` at x 0.85/1.72/2.59 (z -6.6) — mint cabinet + wood top
  style ဖြင့် အတန်းရှည်; 旧 KitchenCounter (3.6w beige) → **pedestal 1.0w mint**
  (x 3.5) + KitchenTop → wood top (1.1w, surface y 0.92) — machine zone သီးသန့်
  (GLB top ပေါ် baked props နဲ့ မထိစေရန်); machine Model y 0.98→0.92, Body
  collider y 1.158, Tray y 0.96, Cups y 0.96 — heights အတန်းနဲ့ တညီ;
  `Shop/CounterColl` invisible CSG collider (2.56×0.9×0.7) + **coll_only meta**
  (CounterColl visible ဖြစ်နေတာ v50.9 fix); 旧 stove-order check ကို probe_multi
  coffee-aware ပြင်
- **CoffeeMachine Core Loop (v50.9)** — menu_data.gd coffee dish ("ကော်ဖီ",
  80 ks, icon `icons/coffee.png` flat style, BREW 3s);
  coffee_machine.gd `menu_hint()` ("Brew Coffee") + `interact_empty()` (လက်ဗလာ
  + E → item_cup.tscn spawn on Tray → brew → CoffeeFill ပြ) — receive_item
  (ခွက်ကိုင်ပြီး E) လည်း အလုပ်လုပ်ဆဲ; customer.gd — coffee order မှာ cup_item
  `has_coffee` ဖြင့် လက်ခံ (dish_id special-case); stove.gd — `_find_waiting_customer`
  coffee order ကျော် (station ခွဲထား — မီးဖို ချက်၊ စက် ဖျော်); stove က coffee
  dish ချက်မရ (guard)
- **Verify** — probe_coffee (အသစ်) — buy→reveal→coffee order→"Brew Coffee" hint→
  brew→has_coffee→serve→**pay 80 ks** ALL PASS; walk 6/6 ratio 1.00 + state ALL
  PASS + multi ×3 ALL PASS (coffee path ပါ) ✓; in-game shot — mint counters +
  machine မြင်ရ (g3d_coffee_ingame.png) ✓

**v50.10 — grab3d HD furniture sweep ၂၂ model (user — "မထည့်ရသေး HD တွေ တခုချင်း ထည့် + အလုပ်လုပ်အောင်လုပ်")** —

- **Survey ရလဒ်** — tables/chairs/stove/fridge/door/POS-counter/coffee/kitchen-
  counters = HD ပြီးသား; Art1/2 + MenuBoard = menu texture ပါတဲ့အတွက် KEEP;
  outdoor TableO = ext 45 HD ပြီးသား (CSG = coll_only)။ grab3d catalog probe —
  27 slug ရ (bar-counter/bar-stool/cash-register/range-hood/kitchen-sink/
  cake-stand/kitchen-island/dish-rack/ceiling-lamp/wall-clock/picture-frame/
  wall-art/table-lamp/floor-lamp/flower-pot/dining-chair/awning/ceiling-fan/
  microwave/toaster/vase...)
- **Install 22 GLB (ext 217–236)** — Phase 1 kitchen: HoodHD (HoodBody/Chimney
  hidden, coll ချန်), SinkHD x0 z-6.6 (SinkColl invisible CSG coll_only),
  ToasterHD (pedestal), MicroHD (Cupboard ပေါ်); Phase 2 POS: RegisterHD +
  TableLampHD (PosMachine CSG 5 hidden, coll ချန်), CakeStandHD + VaseHD (display
  case ပေါ်); Phase 3 seating: BarHD1/2 (BarBase/Top ချန် coll), StoolBHD1-3 +
  StoolHD1-4 (stool CSG hidden), CommIslandHD (CommTop/Legs hidden — scale 0.75
  → top 0.84) + DishRackHD (island ပေါ်), LampHD ×6 (Cord/Shade mesh hidden —
  light မထိ), ClockHD/FrameHD ×2/ArtHD/FloorLampHD; Phase 4 exterior:
  AwningHD (AwningShop ချန်), FlowerPotHD (CSG 6-part hidden — deco_flower
  reveal), ChairO1-4HD (dining-chair — အရင်းချည်း invisible ဖြစ်နေတဲ့ outdoor
  chairs fix!); Phase 5: FanHD + **fan_spin.gd** (rotate_y 2.6 rad/s — အလုပ်လုပ်
  တဲ့ ပန်ကန်)
- **Reveal lists** — stove_kit += SinkHD/SinkColl/ToasterHD; table_kit +=
  CommIslandHD/DishRackHD/StoolHD1-4/StoolBHD1-3; deco_flower += FlowerPotHD;
  ကျန် (register/stand/vase/lamps/clock/frames/art/floor-lamp/fan/awning/
  outdoor chairs) = always visible
- **⚠️ OOM debug notes (နောက်ထပ် HD sweep အတွက် မမေ့သင့်)** — 22 GLB တပြိုင်နက်
  load = RSS 3.2GB → 4GB cgroup kill။ အကြောင်း — grab3d textures 2048² JPEG →
  runtime lossless ctex decode။ Fix = GLB embedded images 512² ချုံ့
  (scripts/shrink_glb_textures.py — **bufferViews image views မှာ "buffer": 0
  key မပါရင် Godot GLTF parser ERR_PARSE_ERROR + buffers[0].byteLength ကို
  new BIN size ပြောင်းရမည်** — နှစ်ခုလုံး မလုပ်ရင် silent valid=false);
  stale .import (valid=false) + extracted sidecar *.jpg တွေက reimport တားဆီး
  နိုင် — sweep မလုပ်ခင် sidecar + .import + .godot clean ရမည်။ ရလဒ် — RSS
  530MB ✓
- **Verify** — probe_mem (22 model တစ်ပြိုင်နက် render) ALL ADDED + RENDERED OK
  RSS 530MB ✓; area shots ×7 (sink/island/dish-rack/stools/bar/register/
  cake-stand/vase/awning/outdoor chairs/lamps/art/clock မြင်ရ) ✓; **FAN spin
  PASS (2.74 rad/s ✓)**; coffee ALL PASS + walk ratio 1.00 + state ALL PASS +
  multi ALL PASS ✓

**v50.11 — Phase 1 Van Simulator (Food Truck Hybrid — မြို့ပတ်မောင်း + Parking)**
(user — "စားသောက်ဆိုင်ဂိမ်းကို Van Simulator အဖြစ် ပြောင်း — ဆိုင်ကို ဖျောက်ပြီး
Player က မြို့ထဲ ရောက်နေမယ်" — Phase 1) — **Restaurant စနစ်အားလုံး ဖျက်ခြင်း
မရှိ — ဖျောက်ထားသည်သာ (Phase 2 Food Truck Park Mode ပြန်ဖွင့်လို့ရ)**

- **Van model** — grab3d `camper-van` (CC0 — coral/white retro + pop-up roof;
  `assets/models/camper-van.glb`) + **bonus `food-truck.glb`** (serve hatch/menu
  board ပါ — Phase 2 အတွက် ကြိုတင် ဒေါင်းလုပ် ထားပြီး)။ GLB ထဲ ဘီး node ၄ ခု
  (`camper-van_wheel_fl/fr/rl/rr`) သီးသန့် ခွာပြီးသား — runtime မှာ VehicleWheel3D
  အောက် `reparent()` လုပ်သည် → **ရှေ့ဘီး ၂ ဘီး steering + ဘီး ၄ ဘီးစလုံး
  spin/suspension အလိုအလျောက်** (model front = +Z)
- **main.tscn hide (static)** — Shop / City / Ground / StoveStation /
  CustomerManager / StoryManager / SupplyManager / Player / ShopUI / UI =
  `visible = false` + `process_mode = 4` (PROCESS_MODE_DISABLED)။
  **van_mode.gd (Main root script — Phase 2 restore hook)** — Player/Crosshair +
  Player/TouchUI (CanvasLayer — Node3D.visible မဖုံးသဖြင့် runtime မှာ ထပ်ဖျောက်)
  + hidden subtree ထဲ collision အားလုံး ပိတ် (**166 ခု — CSG use_collision off +
  CollisionObject3D layer/mask 0 — invisible wall မဖြစ်ရန်**)။
  `restore_restaurant()` ခေါ်ပါက visible + process + collision အားလုံး ပြန်
  (Phase 2 အတွက်)။ mouse = VISIBLE + `emulate_mouse_from_touch = true` (van mode
  အတွင်းသာ — Player mouse capture ကို ပြန်လွှတ်)
- **van_city.gd (VanCity node — procedural မြို့ map)** — road grid 5×5
  (လမ်း အကျယ် 14m — x/z ∈ {-160, -80, 0, 80, 160}, N-S လမ်း 5mm အမြင့် ကွာ —
  z-fight ရှောင်), lane dashes + zebra crossing (MultiMesh — draw call ၁ ခု),
  sidewalk (collision မပါ — Van ဖြတ်လမ်းလွယ်), **building placeholder 28 ခု**
  (`Buildings/Block_X_Z > Bldg_*` node structure — Kenney City Kit / Quaternius
  assets နှင့် အစားထိုးရလွယ်), Park block (သစ်ပင် ×9 + တောင်ပက် + လမ်းကြောင်း),
  Plaza block (ရေပန်း + မီးတိုင်), **Parking Spot ၃ နေရာ** — P1 "Park ရှေ့"
  (-76.5, -40) / P2 "လမ်းဆုံ" (76.5, 8) / P3 "Plaza Parking" (140, -40) —
  paint box + P ဆိုင်းဘုတ် + မြန်မာ 3D title + Marker3D (group
  `van_parking_spot`)၊ street lamps/trees၊ **city-kit-nyc.glb skyline backdrop
  ×2** (67k tris single mesh — cast shadow off)။ `assets/models/Textures/
  colormap.png` အသစ် ထည့်ပြီး — city kit missing texture error ၈ ခု ပျောက်
  (v49 ကတည်းက ရှိတဲ့ warning ပါ ပြောင်းသွား)
- **camper_van.gd (VanRig node — driving controller)** — VehicleBody3D (Jolt ✓
  test_vphys.tscn ဖြင့် အတည်ပြု) mass 900 + center of mass နိမ့် (0, 0.55, 0),
  VehicleWheel3D ×4 (radius 0.34 / rest 0.12 / stiffness 42 / friction 3.5),
  engine 1150/wheel + top speed 15 m/s, အရှိန်မြင့်လျှင် steering ထောင့်
  လျှော့ (0.55→0.20 rad), ရှေ့သွားနေစဉ် နောက်ပြန် input = brake, **spot အနီး
  4.5m + အရှိန် 1.2 m/s အောက် → PARK ဖွင့် → freeze** (R key = ပြန်ညှိ);
  third-person follow camera (smooth exp-lerp + look-ahead)
- **van_ui.gd (VanUI CanvasLayer — mobile touch + HUD)** — ◀▶▲▼ touch buttons
  (Control._gui_input — ScreenTouch + Mouse နစ်မျိုး; Polygon2D arrow — font
  မမှီ), **PARK/GO ခလုတ်** (spot မရှိ = disabled), speed km/h + status line +
  toast (မြန်မာ — UIFont)။ Keyboard WASD/Arrow = project move_* actions ပြန်သုံး
- **စမ်းသပ်** — headless `res://test_van_runner.tscn` — စစ်ဆေးချက် **၂၇ ခု ALL
  PASS** (hidden 12 + collisions 166 off + spots 3 + road/park colliders + wheels
  4/meshes 4/steering 2 + drive 25.5m @ 36.5km/h + turn 0.96 rad + stop +
  park detect/freeze/GO text/unpark + **ဆိုင်ဟောင်းနေရာ (0,0) invisible wall
  မရှိ**) + boot 0 error + xvfb မြင်ရ shots ×3 (overview/driving/parked —
  build tag hidden ✓, ground 1400m — horizon void ပျောက်) —
  `build_v50/shots/van_01..03.png`

**v50.12 — Phase 1.5 Enter/Exit Van (ကားတက်/ကားဆင်း — Walk/Drive mode)**
(user — "Player က မြေပြင် Van ဘေးမှာ နေရာချပြီး joystick နဲ့ လမ်းလျှောက် — ကားအနီး
ရောက်တဲ့အခါ + Play ခလုတ်ပေါ် — နှိပ်ပြီး ကားစတင်မောင်း — ထွက်ခလုတ်နှိပ်ရင် ကားခနရပ်
ပြီး Player ကားအနီး မြေပြင်ပေါ် ပြန်ဆင်း — joystick ပြန်ပေါ်" — စစ်ဆေးချက် ၅၄ ခု
ALL PASS ဖြင့် အတည်ပြုပြီး)

- **camper_van.gd** — `occupied` flag အသစ် — Player ကားထဲမှာရှိမှသာ drive
  (`_physics_process`) + follow cam (`_process`) အလုပ်လုပ် — Walk mode မှာ
  WASD/touch နှိပ်စေကာမူ Van မသွား (lockout test — moved=0.00m PASS)။
  `snap_cam()` — ကားတက်သည့်အချိန် camera ကို Van နောက် ချက်ချင်း ခေါက်ဆွဲ
  (exit နေရာ အဝေးမှာ ရပ်ထားလျှင် ဆွဲပြောင်းချုပ် မဖြစ်ရန်)
- **van_mode.gd** — WALK/DRIVE state machine —
  - boot = WALK — Player/Crosshair/TouchUI ကို static hide စာရင်း (HIDDEN)
    မှ ဖယ်ရှား + `_enter_walk_mode()` — Player ကားဘယ်ဘက် 2.6m မြေပြင်ပေါ်
    နေရာချ + ကားဘက် look_at + Van freeze + player camera current
  - `_set_player_active(on)` — Player visible/process/collision (layer/mask
    save → 0 → restore) + Crosshair + TouchUI (force_touch_ui သို့ touchscreen
    ပါမှ) ဖျောက်/ပြ — CanvasLayer သီးသန့် စနစ် (Node3D.visible မဖုံးသဖြင့်)
  - `enter_van()` — Player ဖျောက် + collision ပိတ် + FollowCam current +
    snap_cam + Van unfreeze + occupied=true + VanUI drive mode + toast
    "ကားထဲ တက်ပြီးပါပြီ — မောင်းနှင်ပါ!"
  - `exit_van()` — `_enter_walk_mode(false)` — Van ခနရပ် (freeze + velocity 0)
    + Player ကားဘေး y+0.5 နေရာချ (gravity settle — test y=0.03 floor=true) +
    joystick ပြန်ပေါ် + toast "ကားဆင်းပြီးပါပြီ — လမ်းလျှောက်နိုင်ပါပြီ!"
  - `player_near_van()` — NEAR_DIST 3.5m အတွင်းလား (VanUI "+ Play" + E key
    သုံး); **E key = ကားတက်/ဆင်း** (PC shortcut — R = ပြန်ညှိ အတိုင်း)
- **van_ui.gd** — `set_mode()` — drive ခလုတ်များ (◀▶▲▼ + PARK + speed HUD) ကို
  Walk mode မှာ ဖျောက်; **"+ Play — ကားတက်မယ်"** (အပြာ — အောက်ဗဟို) — Walk mode +
  ကားအနီး ရောက်မှသာ ပေါ် (per-frame proximity check); **"ထွက်မယ် — ကားဆင်း"**
  (လိမ္မော် — နေရာတူ swap) — Drive mode မှာ ပေါ်; `_styled_btn()` helper
  (PARK/Play/Exit ပုံစံတူ); `toast()` public method; hint စာသား mode အလိုက်
  ပြောင်း (walk — "Joystick = လမ်းလျှောက် | ကားအနီးသွားပြီး + Play (E)")
- **စမ်းသပ်** — test_van_runner စစ်ဆေးချက် **၅၄ ခု ALL PASS** (အသစ် —
  player_beside_van 2.6m / van_frozen_walk / player_cam_current_walk /
  enter_visible_near / enter_hidden_far 102m / enter→drive mode + player
  hidden + coll off + cam swap + UI swap / exit→player_on_ground +
  coll restored + touch_ui back + van_frozen / **walk_drive_lockout
  moved=0.00m** / reenter_drive_works 2.2m) + drive 24.9m @ 36.3km/h +
  turn 0.95 rad + park/unpark မှန် + boot 0 error (ERR_CANT_OPEN = ALSA audio
  headless သာ — ဂိမ်း မထိခိုက်)
- **xvfb shots ×4** — van_01_walk_overview (joystick + "+ Play" + JUMP/GRAB +
  Walk Mode status) / van_02_walk_play (first-person ကားဘေး + Play ခလုတ်) /
  van_03_driving (follow cam + ထွက်မယ် ခလုတ် + 9km/h + PARK disabled) /
  van_04_parked (GO ခလုတ် + parked toast + Park နေရာ ဆိုင်းဘုတ်)

**v50.13 — Van drive smooth fix (မောင်းရင် ထစ်တာ/အနောက် ကျန်သလို မြင်ရတာ)**
(user — "ကားမောင်းရင် ကားက ထစ်နေသလို — အနောက်ကို အနည်းငယ် ကျန်ခဲ့သလို —
Godot အဆင့်မြင့် စနစ်သုံးပြီး ချောမွေ့အောင် လုပ်ပေး") — အကြောင်းရင်း ၂ ခု —

1. **Camera ↔ Van update အနှုန်း မတူ** — Van body က physics tick (60Hz) တိုင်း
   ရွှေ့ပြီး follow camera က raw `global_position` (physics အတိအကျ) နောက်
   လိုက်သဖြင့် render frame များကြား ကား ရှေ့နောက် ချုပ်တာ မြင်ရသည်။ Fix —
   **physics/common/physics_interpolation = true** (project setting — 4.4+
   engine-level အဆင့်မြင့် စနစ် — physics tick ကြား transform များကို render
   အတွက် ချောချော interpolate) + camera က **`get_global_transform_interpolated()`**
   (4.5 method — 4.6 မှ property ဖြစ်) ဖြင့် ပြသော နေရာကိုသာ လိုက် → camera နဲ့
   ကား အနှုန်းတူ → ထစ်တာ ပျောက်
2. **Top speed engine force ခုတ်/ဖွင့်** — speed > 15 m/s ရောက်ရင် engine = 0
   ခုတ်ပြီး အရှိန်ကျလျှင် ပြန်ဖွင့် — 1-2Hz တွန်းတာ/ထစ်တာ ဖြစ်သည်။ Fix —
   soft ramp `engine *= clamp(1.0 - (speed-TOP)/2.5, 0, 1)` — တဖြည်း လျှော့

- **camper_van.gd** — FOLLOW_DIST/H/SPEED constants (FOLLOW_SPEED 5.0 → 8.0 —
  rubber-band ကပ်ကပ်လိုက်); `_build_camera` — `_cam.physics_interpolation_mode
  = OFF` (documented pattern — process-time moved nodes မှာ interpolation ON
  ထားရင် တစ် tick နောက်ကျ ပြသည်); `reset_interp()` — body + wheels + cam
  reset (teleport smear ကာကွယ် — project setting Auto-on-teleport နဲ့ နှစ်ခုလုံး);
  `reset_van()` — reset_interp ခေါ်
- **van_mode.gd** — `_enter_walk_mode` — player နေရာချပြီး
  `reset_physics_interpolation()` (exit ဆင်းချိန် smear မဖြစ်ရန်)
- **player.gd** — `_ready` — `$Camera3D.physics_interpolation_mode = OFF`
  (mouse/touch look က process-time rotation — camera ကိုယ်ပိုင် interpolation
  ပိတ်မှ လှည့်တာ ချက်ချင်း ပြ; body ကတော့ interpolation နဲ့ ချောဆော်)
- **probe_van_shots.gd** — spot teleport ပြီး reset_interp ခေါ်
- **စမ်းသပ်** — headless 54 checks ALL PASS + **SCRIPT ERROR 0** (မှတ်ချက် —
  4.5 မှာ `global_transform_interpolated` property မရှိ — method
  `get_global_transform_interpolated()` သာ သုံးရမည် — ပထမ run မှာ 54 PASS
  ရော SCRIPT ERROR spam ပါခဲ့ — docs 4.5 Node3D ဖြင့် အတည်ပြုပြီး ပြင်);
  xvfb shots ×4 ပြန်ရိုက် — van_03 driving framing မှန် ✓

**v50.14 — Van ဘီးပျောက်တာ fix (Walk/Parked mode မှာ ဘီးမမြင်ရ)**
(user — "ဂိမ်းထဲမှာ ကားဘီးပျောက်နေသလားလို စစ်ပေး") — **အတည်ပြုချက်** —
wheel check probe (probe_wheel_check.gd) ဖြင့် parked side shot ရိုက် —
Walk mode (Van frozen) မှာ ဘီး ၄ ဘီးလုံး ပျောက်နေ (ဘီး transform ပျက် —
`VW gpos=(0,0,0)` မြေအောက်)၊ driving မှာတော့ မှန်သည် — **အကြောင်းရင်း** —
Godot 4.5 engine ပြဿနာ — **physics_interpolation ON + VehicleBody freeze
တွဲရင် VehicleWheel3D transform များ ပျက်သည်** (interpolation OFF ဖြင့်
နှိုင်းရှု — parked ဘီး လုံးဝ မှန် → interpolation က အကြောင်းရင်း အတည်ပြု)

- **camper_van.gd** — (၁) ဘီး node ၄ ခု `physics_interpolation_mode = OFF`
  (ဘီးများ body ၏ interpolated နေရာနှင့် ပူးတွဲ ပြ — driving ချောမွေ့ မပြောင်း
  — driving side shot ဖြင့် အတည်ပြု) (၂) `set_interp_enabled(on)` — frozen
  (Walk/PARK) မှာ body interpolation OFF၊ မောင်းချိန် INHERIT ပြန်ဖွင့်;
  `set_parked()` နှစ်ဘက်လုံး + `reset_van()` မှ ခေါ် (၃) enum မှတ်ချက် —
  `Node.PHYSICS_INTERPOLATION_MODE_INHERIT` (INHERITED မဟုတ် — ED မပါ;
  enum က Node class မှာ — ClassDB ဖြင့် စစ်)
- **van_mode.gd** — `_enter_walk_mode` — freeze ပြီး `set_interp_enabled(false)`;
  `enter_van` — unfreeze ပြီး `set_interp_enabled(true)` (v50.13 ချောမွေ့မှု
  မပြောင်း — body pump မောင်းချိန်မှာသာ ON)
- **စမ်းသပ်** — wheel check probe: parked `local=(0.81,0.46,1.588)` mount ✓ +
  side shot ဘီး ပြန်မြင်ရ ✓ / headless **54 checks ALL PASS + SCRIPT ERROR 0** /
  probe shots ×4 re-render ✓ (wheel_01/wheel_02 side shots — shots/ ထဲ သက်သေ)

## ညှိနိုင်တဲ့ တန်ဖိုးများ

- `menu_data.gd` — DISHES ထဲ dish ထပ်ထည့်ရင် dictionary ပုံစံတူ ကူးပြီး
  `icons/` ထဲ PNG တင်ပါ (Bubble က အလိုအလျောက် သုံးမည်)
- `customer.gd` — `order_delay_min/max` (0.5–1.0s), `eat_time` (6s)
- `customer_manager.gd` — `max_customers` (3 — upgrade များနဲ့ တိုးနိုင်; hard cap
  `MAX_CONCURRENT = 3`), spawn ကြားချိန် (8s — Marketing upgrade နဲ့ 4s),
  ထွက်ပြီးနောက် နောက်သူခေါ်ချိန် (2s)
- Bubble အရွယ် — `order_bubble.tscn` ထဲ pixel_size / font_size (card 0.512m —
  လူခေါင်းအရွယ်); ဖုန်းမှာ ပိုကြီးချင်ရင် `customer.tscn` ထဲ OrderBubble scale
  1.2 လောက်ထိ တိုးနိုင်သည်

**v50.15 — Phase 2: Food Truck Park Mode (ဆိုင်ဖွင့်/ရောင်း/ဆိုင်သိမ်း)**
(user — Phase 1 ပြီးနောက် — economy/Order/Cooking ဖျက်မပစ်ဘဲ ပြန်သုံးပြီး
Park Mode ၄ ချက် တည်ဆောက်ပေးရန်) — **mode ၃ မျိုး** — walk / drive /
**truck (TRUCK_OPEN_MODE)** —

၁။ **Parking Spots + Mode ပြောင်း** — Spot ၃ နေရာ (Spot_Park/Intersection/Plaza
— SpotCenter Marker meta `title` + **`mult`**) + VanUI "ဆိုင်ဖွင့်မယ် — Open
Truck" ခလုတ် (drive + parked + spot ပေါ်မှ ပေါ် — `_process` စစ်) →
`van_mode.open_truck()` — Drive lock (parked freeze + occupied=false) + Player
kitchen ဘက် (van ညာ) ဆင်း + **`van.set_truck_open(true)` hook**
(camper_van.gd — အမိုး/ပြတင်း GLB animation နေရာ အသင့်)

၂။ **Economy/Order/Cooking ပြန်ချိတ်** — **truck_service.gd (အသစ်)** — Van ညာဘက်
**Kitchen** (KitchenCounter + **TruckStove** — stove.gd script ပြန်သုံး —
PotBody/Slot/CookArea/ProgressBG ကို code နဲ့ တည်ဆောက်; `_stove_bought()` —
truck_service group တွေ့ရင် story bypass); ဘယ်ဘက် **Hatch** (Counter + Awning +
Poles + OPEN ဆိုင်းဘုတ် — ဖွင့်တာနဲ့ ပေါ်); ShopUI visible (ဆိုင်ဝယ်/upgrade —
FOR SALE banner ဖျောက်); Order Bubble — customer.tscn အတူ

၃။ **Customer Queue** — customer.gd **`queue_mode`** (navmesh မလို — မြို့ open
ground straight-line; `begin_queue(qpoint, face, exit, service)`) — Queue Point ၃
နေရာ (Hatch ရှေ့ Q0/Q1/Q2 — 1.2m စီ) — spawn (van ဘယ်ဘက် 9-13m, interval =
6s ÷ mult) → လမ်းလျှောက် → ရပ်ပြီး Order → stove `menu_hint`/`interact_empty` →
dish → Player Serve (raycast → `receive_item` — အရိုးစွဲ flow အတူ) → စား →
**TruckService.customer_paid(amount × mult)** → economy.add_money → ထွက် —
**spot multiplier** — Spot_Park ×1.2 / လမ်းဆုံ ×1.0 / **Plaza ×1.5** (ဝင်ငွေ +
လာနှုန်း) + VanUI money label ("Money — spot ×mult")

၄။ **Close Truck** — VanUI "ဆိုင်သိမ်းမယ် — Drive" → `van_mode.close_truck()` —
`svc.shutdown()` (spawn ရပ် + ဖောက်သည် ဖျက်) + service node ဖျက် (kitchen/awning
အတူ ပျောက်) + Player held dish ဖျက် + ShopUI ဖျောက် + `set_parked(false)` (v50.14
interpolation ON အတူ) → **DRIVE** ဆက်မောင်းရ (91 checks — drive_after_close_moves
✓)

- **စမ်းသပ်** — headless **91 checks ALL PASS + SCRIPT ERROR 0** (Phase 1 54 +
  Phase 2 37 — guard/parked/open/kitchen-nodes/queue-mode/multiplier/order/
  cook/serve/pay/close/drive); xvfb **truck shots ×5** — truck_01_open (kitchen
  + hatch + awning + money ×1.5 label) / truck_02_queue (ဖောက်သည် ၃ + bubbles) /
  truck_03_cooking (pot + progress panel) / truck_04_serve (bubble "ကြက်ကင် 150
  Ks" + Tap GRAB to Serve) / truck_05_closed_drive — ငွေ **+225 = 150×1.5** ✓
- **မှတ်ချက်** — truck menu မှာ ကော်ဖီ မပါ (`TRUCK_MENU` — CoffeeMachine မပါ;
  `MenuData.get_random_dish_from(ids)` အသစ်); parking spot ပေါ်မရပ်ခင် ဖွင့်၍
  မရ (guard); R reset ကို truck mode အတွင်း မနှိပ်ပါနဲ့ (service က ကားနေရာ
  ပြောင်းသွားစေမည် — close ပြီးမှ R)

**v50.16 — Phase 3 (ပထမအဆင့်): Anime Style Sky Shader**
(user — Day-Night Cycle မထည့်မီ — anime sky shader တစ်ခုတည်း စမ်းထည့်;
Android FPS မကျအောင် ပေါ့ပါးစွာ) —

၁။ **shaders/anime_sky.gdshader (အသစ်)** — `shader_type sky` — နောက်ကွယ်
gradient (ပြာ ၂ မျိုး) + နေ disc/glow (LIGHT0_DIRECTION) + horizon haze +
**တိမ် ၂ လွှာ** (horizon cylindrical UV ၂ layer + top-cover rotate) + cloud
motion (TIME အခြေခံ — ပေါ့ပါး) — group_uniforms ဖြင့် Inspector မှာ အလွယ်
ပြင်နိုင် (background/sun/horizon/cloud_shape/cloud_colors/cloud_motion)

၂။ **main.tscn ချိတ်ဆက်** — ext_resource `asky1` (Shader) + sub_resources —
`FastNoiseLite ×2` (`noise_hor` freq 0.012 / `noise_top` seed 42 freq 0.02 —
octaves 3) + `NoiseTexture2D ×2` (256² — `seamless = true`) + `ShaderMaterial
(sky_anime_mat — cloud_hor_tex/cloud_top_tex ချိတ်)` + `Sky (radiance_size =
1 — RADIANCE_SIZE_64 mobile အတွက် သေး)` — Environment `env` background_mode
= 2 (Sky) အတိုင်း ဆက်သုံး (ProceduralSkyMaterial အစားထိုး); Ambient —
COLOR (1, 0.9, 0.78) ×0.28 အတိုင်း (sky radiance dependency မရှိ — mobile
ပေါ့)

၃။ **Sun (DirectionalLight3D)** — `light_color = (1, 0.96, 0.9)` (အပူရောင်) +
`light_energy = 1.15` (shader sun/glow နဲ့ လိုက်အောင် အနည်းငယ် မြှင့်);
shadow settings အတိုင်း (max distance 16 — mobile နဲ့ ကိုက်)

- **စမ်းသပ်** — headless **96 checks ALL PASS + SCRIPT/SHADER ERROR 0** (sky ×5
  checks — ShaderMaterial + anime_sky.gdshader path + seamless noise ×2 +
  radiance 64 + sun tuning; Phase 2 ၉၁ အားလုံး ပြန်အောင်မြင်); xvfb shots —
  **sky_01_horizon** (နေ disc + glow + တိမ်) / **sky_02_top** (top-cover တိမ်) /
  **sky_03_city** (မြို့ + Van + anime sky အတူ) + truck shots ×5 ပြန်ရိုက် —
  Phase 2 flow (queue/order/serve +225 Ks) မပျက် အတည်ပြု ✓
- **မှတ်ချက်** — တိမ် ပုံစံ မကြိုက်ပါက Inspector → WorldEnvironment → Sky →
  ShaderMaterial → Shader Parameters (cloud_top_scale / clouds_power /
  cloud_hor_scale တို့ကို ချိန်ပါ); sun_dir တွက်ချက်မှု — light ၏ `+basis.z`
  သည် နေဘက် (LIGHT0_DIRECTION) — probe များမှာ သုံးသည်

**v50.17 — Phase 3 ဒုတိယအပိုင်း: Day-Night Cycle + Sky/Cloud ညှိ + HUD ရှင်းလင်း**

၁။ **scripts/day_night.gd (အသစ်) + main.tscn DayNight node** —
`time_of_day` 0..24 နာရီ (`hours_per_sec = 0.05` — ၁ ရက် ≈ ၈ မိနစ်) —
keyframes ၈ ခု (၀ ည / ၅ မွန်းတွံ / ၆.၅ နေထွက် / ၉ မနက်ခင်း / ၁၃ မွန်းတည့် /
၁၇ ရွှေအောင်း / ၁၈.၈ နေဝင် / ၂၁ ည) smoothstep blend — Sun (DirectionalLight3D
၁ ခုတည်း — နေ+လ) rotation/color/energy + anime sky uniforms (back_color ×၂ /
cloud bright+dark+edges_add / hor_add / sun_color / sun_size / glow alpha) +
Environment ambient — အဆင့် ၄ ခု — မနက်ခင်း 5–10.5 / နေ့ခင်း 10.5–16.5 /
နေဝင်ဆည်းဆာ 16.5–20 / ညဘက် 20–5 (phase_name() + phase_changed signal) —
စမ်းသပ် — `set_time(h)` / `paused` / **Android debug strip** (⏸ ရပ် /
−1h / +1h / speed ×1·×5·×20·×60 — bottom-left, debug build မှာသာ) — ညဘက်
light သည် လ (elev 42° + နေဘက် ပြောင်းပြန် + အပြာ disc) — shadow light
အပို မထည့်

၂။ **Sky/Cloud နူးညံ့ ညှိ** — noise frequency 0.012→0.009 / 0.02→0.013
(blob ကြီး + smooth) + shader overrides — `clouds_power 2.2` (soft falloff) /
`cloud_edges 0.72` (အနား highlight ကျယ်) / `cloud_hor_start/end 0.30/0.46` /
`cloud_top_start/end 0.55/0.68` / `sun_softness 0.25` — ညဘက် — sky
(0.045,0.07,0.16)→(0.10,0.15,0.30) + ambient 0.22 + တိမ် အပြာမှိုင်း —
မှောင်မည်းလွန်းစေမည် မဟုတ် (dn_night_not_black check)

၃။ **HUD ရှင်းလင်း (van_ui.gd)** — status → အပေါ်ဘယ် (x14 y46 — align LEFT) /
truck money → အပေါ်ညာ y84 (player money "Money: … ks" အောက် — align RIGHT) /
truck money text `"Plaza Parking ×1.5 — ငွေ 10,000 Ks"` ("ငွေ" — player line
နဲ့ မတူစေ) — **top-center = Order Bubble zone အလွတ်** — ဖုန်း narrow
မှာလည်း status band (y46-76) နှင့် money (y84) မထပ် (hud_no_overlap check)

- **စမ်းသပ်** — headless **109 checks ALL PASS + SCRIPT/SHADER ERROR 0** (DN ၁၀
  — time advance/noon energy/phase/sunset warm/night dim/not-black/ambient/
  day restore/pause + HUD ၃ — status left/money right/no-overlap; Phase 2
  ၉၁ + sky ၅ ပြန်အောင်မြင်); xvfb — **dn_01_morning / dn_02_day /
  dn_03_sunset (နေ disc + လိုဏ်ဝါ ကောင်းကင်) / dn_04_night (လ + တိမ်မှိုင်း)**
  + truck ×5 ပြန်ရိုက် — park→order→serve→close→drive flow + money မပျက် ✓
- **မှတ်ချက်** — `_apply()` မှာ `sun_glow_color` uniform မထည့်ရသေးရင် Nil
  ပြန်လို့ Variant check ထည့်ထား (tscn မှာ param မပါလည်း ရအောင်); release
  build (`is_debug_build()==false`) မှာ DN debug strip အလိုအလျောက် ပိတ်;
  `hours_per_sec` ကို Inspector မှ လည်း ပြင်နိုင် (0.05 = ၁ ရက် ၈ မိနစ်)

**v50.18 — Phase 3 တတိယအပိုင်း: Grab3D CC0 Nature Environment**

(grab3d.com — **CC0 1.0 Public Domain** · attribution မလို — Light GLB
versions သုံး; zip +7.6MB) —

၁။ **Model ၇ ခု (assets/models/)** — `mountain_range.glb` (16.2×7.4m,
17.3k tris) / `snowy_peak.glb` (9.7×8.1m, 13.3k) / `oak_tree.glb` (7.7×6.9m,
9.5k) / `pine_tree.glb` (3.5×5.7m, 5.6k) / `bush.glb` (1.3×1.1m, 9.2k) /
`boulder_set.glb` (3.4×1.1m, 6.2k) / `daisy_patch.glb` (0.6m, 12.9k — ပန်း) —
အားလုံး single-mesh + 1 material + textures embedded + StaticBody မပါ
(Mountain Hex Tile အကွက်ခုံ ပုံစံ မဟုတ်)

၂။ **scripts/env_props.gd (အသစ်) + main.tscn EnvProps node** —
- **တောင်တန်းဝန်းရံ** — Mountain Range ×10 + Snowy Mountain Peak ×8 (၁၈
  instances — direct MeshInstance) — radius 298±22 ring (မြို့ ±230 အပြင်),
  scale x 11–19 / 7–12, y 6.5–12 / 9–15 (အမျိုးမျိုး), yaw tangent ±0.45 rad
  jitter, base y −5..−14 မြှုပ် (horizon haze) — variety check: scale ၁၇
  မျိုး / yaw ၁၇ မျိုး
- **vegetation MultiMesh ×8 MMI, ၁၅၀ instances** — street trees (GRID
  sidewalk ±10.0 တစ်လျှောက် Oak/Pine, spacing 26–38m, လမ်းဆုံ/spot driveway
  ကင်း) + green belt r172–224 (Pine ×30 / Bush ×20 / Boulder ×8 / Daisy ×12
  — တောင်ခြေ) + Park (−40,−40) / Plaza (120,−40) အနား Bush/Daisy ပန်းခင်း
  (park placeholder သစ်ပင်/ခုံ/fountain/spot r14–16 ကင်း)
- **Mobile** — အားလုံး cast_shadow OFF + collision မထည့် (StaticBody ၀) +
  MultiMesh mesh sharing (draw calls ~၈ ခုသာ) + GLB Light versions —
  စုံစမ်း `placement_clearance_ok` self-check + runner က ပြန်စစ်

- **စမ်းသပ်** — headless **118 checks ALL PASS + SCRIPT/SHADER ERROR 0** (env
  ×၉ — node/mountains 18/mm instances 150/clearance/variety 17+17/mm nodes
  8/shadow off/no collision/road clearance worst=10.0m; Phase 2 ၉၁ + sky ၅ +
  DN/HUD ၁၃ ပြန်အောင်မြင်); xvfb — **env_01_ring** (snowy peaks horizon
  ring) / **env_02_street** (street trees + mountain backdrop) /
  env_03_plaza + truck ×5 ပြန်ရိုက် — park→order→serve→close→drive + queue
  bubbles/HUD မပျက် ✓
- **မှတ်ချက်** — တောင်များ အနေရာ RNG seed 20261208 (deterministic — ပြင်ရန်
  env_props.gd const များ); vegetation ပိုများချင်ရင် `_place_vegetation()`
  ထဲ counts တိုးပါ (MMI ၁ ခုစီ instance အများကြီး ခံနိုင်); Grab3D မှ Bush
  သည် ပန်းမပါ leafy shrub ဖြစ်သဖြင့် ပန်းအတွက် Daisy Patch ပါ ထည့်ထား

**v50.19 — Phase 4 ပထမအပိုင်း: Grab3D CC0 Cozy Villagers (NPC/Customer)**

(grab3d.com — **CC0 1.0 Public Domain** · Cozy Villagers Kit ၈ ယောက် +
Cozy Animals Kit Cute Dog/Cat — zip +2.9MB) —

၁။ **Model ၁၀ ခု (assets/models/)** — `cozy-villager-farmer/gardener/
fisherman/grandma/doctor/firefighter/shopkeeper/kid.glb` (6.4–7.4k verts,
230–280KB စီ) + `cute-dog.glb`/`cute-cat.glb` — single static mesh · feet
y=0 (မြေပြင်နစ်/မြောက်မှု မရှိ) · အရွယ် villager 1.18–1.90m (kid အပါ) ·
dog 0.6m / cat 0.49m — တောင်/သစ်ပင် cozy style နဲ့ တစ်ပြေးညီ

၂။ **scripts/villagers.gd (အသစ်)** — lib — `_entries()` (scene+height cache
တစ်ခါတည်း) · `random_scene()` (villager ကျပန်း) · `random_animal_scene()` ·
PackedScene တစ်ခုတည်း ပြန်သုံး → mesh sharing (draw call မတိုး)

၃။ **scripts/customer.gd ပြင်** — `_ready()` မှာ box limbs (Body/ArmL/ArmR/
LegL/LegR) ဖျောက်ပြီး **Villager GLB visual** ထည့် (customer_manager +
truck_service နှစ်ခုလုံး အလိုအလျောက်) — **OrderBubble.position.y =
height + 0.38** (kid/။ adult အမြင့်အလိုက် — bubble မျက်နှာဖုံးမချ) · sit
sink 0.52 (SIT_SINK_VILLAGER — ခုံထဲ နက်) · **_walk_bob()** — လမ်းလျှောက်
ခြေစစ်ဆင် bob + ကိုယ်တုန် အနည်းငယ် (procedural — rig မပါသော mesh အတွက်) ·
_queue_step မှ velocity set (bob အတွက်) · fallback — villager မရှိရင်
box+shirt အတိအကျ ပြန်သုံး

၄။ **scripts/ambient_npcs.gd (အသစ်) + main.tscn AmbientNPCs node** —
plaza/park/sidewalk **stand ၈ နေရာ** (park ×3, plaza ×3, sidewalk ×2 —
roads/spots ကြိုတွက်ကင်း) + **dog/cat ×5** (park ×3, plaza ×2 — ရပ်တည်
ambience) — စု ၁၃ — cast_shadow OFF + collision ၀ + clearance self-check

- **စမ်းသပ်** — headless **127 checks ALL PASS + SCRIPT/SHADER ERROR 0**
  (npc ×၉ — lib v=8 a=2/customer visual h=1.65+bubble 2.03/ambient 13/
  clearance/shadow off/no collision/road clearance; v50.18 ၁၁၈ ပြန်အောင်မြင်);
  xvfb — **truck ×5** (park→order ×3→serve +150→close→drive — villager
  customers queue မျက်နှာမူမှန်) + **npc_01_plaza** (cozy villager + ခွေး) /
  **npc_02_park** ✓
- **မှတ်ချက်** — villager models တွင် rig/animation မပါ (kit page ဖော်ပြချက်
  နဲ့ မတူ — static mesh) — လမ်းလျှောက်မှု node move + _walk_bob procedural
  ဖြင့် အလုပ်လုပ်; customer ၁၁ ယောက်ကျော်ပြီး spawn ကန့်သတ်အတိုင်း (MAX_
  CONCURRENT 3 — ဆိုင်ထဲ / queue ၃ ယောက်); ambient နေရာထပ်တိုးရင် STANDS
  const ထဲ ထည့်ပါ (road/spot ကင်းရမည်)

## သတိထားစရာ (v49 မှ ဆက်လာသော — ဒီ build မှာ မပြင်ထားပါ)

- ~~တချို့ GLB model import လုပ်ရင် `Textures/colormap.png` missing warning~~
  **v50.11 တွင် colormap.png ထည့်ပြီး** — error မပါတော့ပါ
- ~~`main.tscn` ရဲ့ `load_steps` အရေအတွက် ၁ လုံးနည်း~~ **v50.11 တွင် 105 ဖြင့်
  မှန်ကန်ပြီး** (ext_resource အသစ် ၄ ခု ပါ)
- ပထမဆုံး open လုပ်တဲ့အခါ import စနစ်က icons/*.png အသစ်များကို အလိုအလျောက်
  import လုပ်မည် (Import dialog တက်ရင် OK နှိပ်ပါ)

## Phase 2 နောက်အဆင့် (Van — Food Truck Park Mode အကြံပြုချက်)

- `van_mode.gd restore_restaurant()` — ဆိုင်စနစ် ပြန်ဖွင့် hook အသင့်ရှိ
  (v50.12 မှာ Player ကို HIDDEN မှ ဖယ်ထားသဖြင့် — restore ထဲ
  `_set_player_active(true)` + exit_van() ခေါ်ခြင်း ထပ်ထည့်ရမည်)
- **Enter/Exit စနစ် အသင့်ရှိ** — Parking ပြီးလျှင် Player ကားဆင်းနေရာမှ food-truck
  hatch ဆီ ချဉ်းကပ် → ရောင်းခန်း/order စနစ် ဖွင့်ရန် proximity hook နှင့်
  အလားတူ လုပ်နိုင် (player_near_van() ပုံစံ ပြန်သုံး)
- Cooking/Order/Customer စနစ်များ — ဖျောက်ထားသည်သာ — Van ရှေ့ hatch (food-truck
  model) နှင့် ချိတ်ဆက်ရန်; Customer Queue — ခုံ reserve အစား spot queue ပြောင်း
- Parking Spot ၃ နေရာ အနီး — ဖောက်သည် spawn နေရာ + စျေးကွား multiplier
  ထည့်ရန် (Park/လမ်းဆုံ/Plaza)

## Phase 5.0 — မြို့သုံးမြို့ မြေပုံ Skeleton (v51.0 — 2026-12-08)

**Build — v51.0 · headless runner 157 checks ALL PASS · world probe shots ×7**

- `scripts/van_world.gd` (NEW — `VanWorld` node · main.tscn ext `vw1` ·
  load_steps 114) — ground **2800×2800** · Town 2 Forest Valley (Mountain Road
  A/B1/B2/C + dirt roads + Lake + **Overlook Parking ×2.0** meta "Forest
  Overlook") · Town 3 Busy Central City (grid 4×3 + Harbor Pier + Sea +
  **City Center Parking ×3.0** meta "City Center Plaza") · တံတား ၃ ဆူ —
  မြစ်ကူးတံတားကြီး ၂ ဆူ (z=0 / z=−600 — deck y1.2 · ramp 32m 4.3°) +
  သစ်သားတံတားငယ် (stream ကူး — deck y0.9 · ramp 12m) — flat deck collider +
  rails + water Area top y1.0 အောက်မှာ ကား body ≥1.16 (false reset မဖြစ်ရ) ·
  **Water Reset Area ၄ ခု** (Lake/Stream/River/Sea → nearest anchor
  respawn_at) · **Invisible boundary walls ±1360** (collision_layer 1|2) ·
  Road signs ×4 (Label3D · Town 1/2/3 + Harbor) · WorldDashes MultiMesh ·
  mesh အားလုံး cast_shadow OFF
- `van_city.gd` — `_build_ground()` → no-op (ground 2800 VanWorld မှ ဆောက် —
  နှစ်ခု ထပ်နေ z-fight ရှောင်)
- `camper_van.gd` — `respawn_at(pos, yaw, keep_frozen)` အသစ် (walk mode
  freeze ထိန်း)
- `van_ui.gd` — **zone label HUD** (top-center · mode အားလုံး — van_world
  zone_name_for) · speed label → top-right ရွှေ့
- `env_props.gd` — `MTN_EXCLUDE` corridors ×3 (Mountain Road / East road +
  river / Town 3 + sea) · `mountain_skipped` · `mountain_positions` ·
  `mountain_corridors_ok` self-check
- `test_van_runner.gd` — Phase 5.0 sections ၁၅–၁၉ အသစ် (spots ×5 meta / walls
  layer+ray / water reset functional / bridge ramp height sampling max_step
  0.15 / **ကားနဲ့ တံတား ဖြတ်မောင်း functional** / zone HUD) · env_mountains
  ≥12 · timeout 400s
- `probe_world_shots.gd/.tscn` (NEW) — world_01 overview · 02 wooden bridge ·
  03 town2 overlook · 04 river bridge · 05 town3 center · 06 harbor pier ·
  07 water reset (shots/build_v50/shots/)
- **Phase 5.1–5.3 အတွက် ချန်ထား** — 3D model အစားထိုး (Town 1 cozy house /
  Town 2 cabin+tent / Town 3 city-kit တိုးချဲ့) · lake oval + pier pillars
  polish · zone menu/unlock စနစ်

## Phase 5.1 — Town 1 Cozy Plaza (v51.1 — 2026-12-08)

**Build — v51.1 · headless runner 168 checks ALL PASS · town1 probe shots ×5**

- **Asset audit** — project ထဲ Cozy House/Cottage GLB သီးသန့် မရှိ (69 GLB စစ် —
  cozy-villager ×8, trees, food-truck သာ) · city-kit-nyc.glb = merged single mesh
  (ခွဲမရ) → **Kenney City Kit (Suburban v2.0) + City Kit (Commercial) +
  Fantasy Town Kit** ဒေါင်းလုဒ် (kenney.nl — CC0 · external colormap.png
  shared) — assets/models/kenney_suburban|fantasy|commercial/ (41 GLB · 3.6MB)
- **Buildings 39 GLB** (`BldgGLB_*` — box fallback 0) — suburban cozy houses
  12 pool + commercial shops 8 pool (SHOP_BLOCKS ၄ ခု) · corner-grid placement
  (±11 · footprint 15–17) · AABB အတိုင်း uniform scale + center/base align ·
  Box collider AABB × scale · cast_shadow OFF အားလုံး · tris 54,082 (avg ~1387/
  building — Android ✓) · front = −Z (probe 3 street မှာ door/window လမ်းဘက် ✓
  FRONT_FLIP=0)
- **Plaza** — fountain-round GLB (6m) + water disc + collider r3 · lantern ×4 ·
  planter ×4 · cart ×2 + parasol ×2 (market stall vibe) — props အားလုံး
  **collision မပါ** (Spot_Plaza r15 / queue / service မပိတ်)
- **Park** — wooden fence ring ×88 (path gap ±6 · collision မပါ) + planter ×4
- **Clearance စံနှုန်း ထိန်း** — building footprint ≤17 + offset ±11 → road gap
  ≥18 (> ±10) · spot rect→center ≥17 (> r15) — runner က 39 rect အားလုံး စစ် ✓
- **Runner ၂၀ section အသစ် ×11** — cozy_bldg_replaced/colliders/shadow_off/
  tri_budget (<150k) · plaza_fountain_glb · plaza_props_glb/no_coll ·
  park_fence_ring · cozy_clearance_roads (±10) · cozy_clearance_spots (r15)
- **probe_town1_shots.gd/.tscn (NEW)** — 01 plaza (fountain/stall/lantern) ·
  02 park fence · 03 street facing · 04 aerial · 05 truck spot (PARK UI) —
  probe camera `current = true` မထည့်ရင် follow cam ပြသည် (မှတ်!)
- **Phase 5.2 အတွက် ချန်** — Town 2 cabin/tent GLB + သစ်တော props · Town 3
  city-kit တိုးချဲ့ + clock tower · zone unlock/menu

## Phase 5.1 Polish — Town 1 Plaza ကွက်လပ်/မြေပြင်/Prop အသေးစိတ် (v51.2 — 2026-12-08)

**Build — v51.2 · headless runner 173 checks ALL PASS · town1 probe shots ×5**

- **Prop source audit** — Grab3D/poly.pizza တိုက်ရိုက် fetch = Cloudflare ပိတ် →
  Kenney CC0 (endpoint အလုပ်လုပ်) ဆက်သုံး — fantasy kit ထဲ **stall / stall-red /
  stall-green / stall-bench / stall-stool** (market stall family!) + rock-small/
  rock-large · racing kit = barrierRed/White (tris 28) · Quaternius bush/daisy/
  boulder စစ် → **tris ~11k စီ ကြီးလွန်း** (Android budget) → polish အားလုံး
  Kenney low-poly သာ သုံး (28-322 tris) · racing grass.glb = flat quad (2 tris)
  → ကျော်
- **Plaza ကွက်လပ်ဖြည့် (+15 props)** — market stall အစစ် stall-red/green ×2
  (awning ပါ · parasol အစား) · stall-bench ×3 (ရေပန်းပတ်လည် r9) · stall-stool
  ×2 · **fountain planter ring ×6 (r5.5 · 60°)** · plaza သစ်ပင်လေး ×2 —
  ခံစားချက် ပြည့်စုံ
- **GroundDetail node (NEW · 30 props)** — လမ်းဘေး tree-small ×10 (sidewalk ±8.7 ·
  intersection/zebra ကျော်) · hedge row ×6 (sidewalk အပြင် ±9.9) · rock-small/
  large ×6 (block ထောင့်မြက်ဇုန် — corridor ±10 အပြင် ≥12) · road work barrier
  ×6 (Spot_Intersection (80,0) ဆုံနား) · Park rock ×2 — တစ်ရောင်တည်း
  မပြန့်စေရန် အရောင်/ပုံစံ ရောစပ်
- **Mobile စည်းမျဉ်း** — polish အားလုံး decor (`coll=false` — StaticBody မပါ ·
  ±10 corridor / r15 / queue / service လုံးဝ မပိတ်) · cast_shadow OFF · tris
  ပေါင်း ~2.5k သာ တိုး · draw call +47 (instances 187 total)
- **Runner ၂၀.၅ polish checks ×5** — plaza_stall_real(≥2) ·
  plaza_bench_planterf(5/6) · plaza_polish_no_coll · ground_detail_props(30 ·
  no-coll) · cozy_glb_total(187) → **168 → 173 checks ALL PASS**
- **probe shots ×5** — 01 plaza (stall awning ×2 + planter ring + bench မြင်ရ) ·
  02 park fence · 03 street (hedge/rock sidewalk) · 04 aerial · 05 truck spot
- **Phase 5.2 အတွက် ချန်** — Town 2 Forest Valley (cabin/tent GLB + မြစ်/တံတား
  တိုးချဲ့) · Town 3 clock tower/commercial တိုးချဲ့ · zone unlock/menu

## Step 1 — Town 1 Stage 1 Foundation (sketch match) — v51.3 (2026-12-09)

**Build — town1_stage1.tscn (standalone) · runner 14 checks ALL PASS · probe shots ×4**
**Sketch**: upload/1796728514376_imgupscaler.ai_General_4K.jpg — "Base Layout &
Road Network (Stage 1: Foundation)" — No Buildings

- **Coordinate plan** — Town1 local 250×150m (x east, z south) · plot rects +
  corridors python pre-check (scripts/geom_check_t1s1.py) → ALL OK (min gap
  10.4m ≥ 10 rule)
- **Anchor layer** — Marker3D ×10 (WestGate/Roundabout/Town2Bridge/NorthBridge/
  ParkingCenter/TurnCircle/PlotA-D) — နေရာချ Anchors မှသာ
- **Path3D ×4** — WestEntry (0,75)→RB · MainStreet RB→(250,40) · SouthernLoop
  RB→(104,96)→(108,114)→(130,126)→(165,132)→(200,122)→(222,100) · NorthSpur
  RB→(105,4) — curve radius ≥ 16m (van r15 စည်းမျဉ်း)
- **Roads** — width 10m (hw 5 · sketch ~10m) — **BoxMesh segments** (bake 4m ·
  overlap 2.5m · 0.3m thick curb look) — SurfaceTool/ArrayMesh နည်း ၂ မျိုးစလုံး
  render မထွက် (compatibility renderer quirk) → BoxMesh = proven path
- **Roundabout** — disc r13 + island r6.5 (StaticBody — road structure ·
  stage1_allowed group) + Fountain footprint dashed ring r3.5 (Future label)
- **North River/Stream** — bank (hw10 · tan) + water (hw8 · blue) ribbons map
  အတွင်းကိုပင် clamp · **bridge rails ×2** (NorthSpur z8-30 · MainStreet x214+
  — wood BoxMesh + StaticBody colliders — stage1_allowed) + "Bridge to Town 2"
  label
- **Van Parking & Service Zone** — lot 36×28 + bays ×3 (paint) + P sign ·
  **Turning Circle r15** — dashed ring 24 ✓
- **Plots A-D** — tint + dashed border + label (future zones · corridor ≥ 9.5
  runner verified) · **BldgGLB = 0** (No Buildings stage)
- **Lessons (bugs fixed)** — ① `DirectionalLight3D.energy` ✗ → **light_energy**
  (script error က sun/env တစ်ခုလုံး မဖန်တီးစေခဲ့) ② SurfaceTool/ArrayMesh custom
  flat mesh = compatibility renderer ထဲ render မထွက် → BoxMesh segments ဖြေရှင်း
  ③ find_child("Roundabout") = Anchor Marker ရှာမိ → get_node path ဖြင့် patch
  ④ 250m camera near=0.05 depth z-fight → probe cam near=0.5 + layers ≥ 0.1m
  ကွာဟ
- **Runner** — anchors/paths len/ribbon hw5+shadow/roundabout island/corridor
  ±10 (non-allowed body = 0)/no_buildings/plots ≥9.5/parking r15 free/
  turn_circle r15/river/bridge rails ×2/shadow_all_off/tri_budget — **14 ALL
  PASS**
- **Stage 2 (နောက်)** — fountain GLB + Plot A-D houses/shops (±10 corridor အတွင်း
  placement) + van integration (main scene ထဲ Stage-1 map ပြောင်း/Mode select)
  + drive test on curved roads

## v51.4 — Town 1 Clean Slate + Perimeter Wall + Gates (2026-12-09)

**User plan**: ① Town 1 ဘေး လေးထောင့် perimeter wall ခဏတည်ဆောက် ② Town 2
ဆက်လမ်း နံရံဖြတ် gate ③ boundary အတွင်း old buildings/skyscrapers/mountains/
trees/props ခဏဖျောက် ④ roads/van/Van Mode/controls/HUD/Town2-3 routes
ပုံမှန်ထား + 60FPS — **runner ALL PASS + probe shots ×4 ✓**

- **CLEAN_TOWN := true** (van_city.gd) — `_build_blocks/props/ground_detail/
  skyline` ချန် · ParkBlock = Lawn/Path slabs သာ · PlazaBlock = Pave slab သာ
  (နောက်အဆင့် 3D model အသစ် ထည့်ရန် မြေကွက် ရှင်းလင်း) — cozy_glb 180 → 0
- **env_props.gd TOWN_CLEAN** — `_place_vegetation()` early-return → Town 1
  street trees (~200) + green belt (~70) + park/plaza flower beds (~26) အားလုံး
  ဖျောက် — **mountains (r~298 ring · နံရံအပြင်ဘက်) backdrop အဖြစ် ကျန်**
- **_build_town_wall()** — ±230 (CITY_EDGE) · h3 · t1.2 stone · **6 segs**
  (north/east gates ±12 အဝ) · 4 gate posts (wood) + 4 corner pillars +
  gate labels ("North Gate → Town 2 (Forest Valley)" · "East Gate → Town 3")
  · collider layer 1|2 (boundary pattern — van/player ထိခတ်) · group
  "town_wall" · shadow OFF
- **Gates = roads ဖြတ်** — RoadNS x=0 (z ±240) north gate ထဲး Mountain Road
  (0,−235) ဆက် ✓ · RoadEW z=0 east gate ထဲး EastRoadW (235..) ✓ — T2/T3
  routes ပုံမပြောင်း · wall/gate ကြောင့် လမ်းပိတ် မရှိ
- **60FPS** — buildings/vegetation/skyline ဖျောက်လို့ draw calls + tris သိသာ
  လျှော့ (GLB ~180 + veg ~290 instances ဖယ်) · boot ပိုမြန်
- **Runner v51.4** — clean checks (no_buildings/no_props_detail/no_skyline/
  tri<20k/plaza_pave_only/park_lawn_only/veg==0/mm_nodes==0) + **wall checks
  အသစ် ×7** (town_wall_bodies=6+layer2 · nodes≥16 · gate_north/east_open ray
  မထိခတ် · wall_solid_north/east ray ထိခတ် · gate_labels · t2_road_through_
  gate) — van drive/park/truck/T2-T3 bridge စစ်ဆေးချက် အားလုံး ဆက် PASS
- **Patch lessons** — ① var rename substring ("he" in _check) → function name
  ပျက် — နာမည်အသစ် prefix သီးသန့် စနစ်တကျ ပြန်ရေး ② python patch script
  tuple close paren (`.replace(...)` နောက် `)`) tokenize နဲ့ အတည်ပြု
- **Files** — scripts/van_city.gd · scripts/env_props.gd · test_van_runner.gd ·
  probe_t1wall_shots.gd/tscn · shots/t1wall_01..04
- **Stage 2 (နောက်)** — sketch (Stage 1 Foundation) layout မှာ new 3D models
  စနစ်တကျ ထည့် (plots/roundabout/river) + wall ကို Town1 sketch zone ထဲ
  ပြောင်းရွှေ့/ချိန်ညှိ ဖြစ်နိုင်

## v52 — Town 1 Compact 140×140 (Step 1+2) — Wall + Roundabout + Loop (2026-12-09)

**User spec (English guide)** — sample image (upload/1796796036148.png) + Step
5 checklist ①② အတိုင်း — ④ ALL PASS + probe shots ×4 ✓

- **Step 1 — Ground & Wall** — inner grass **140×140** (±70 Cozy Grass) +
  outer **300×300** (wall အပြင် မှိုင်းမနေရ) · **single flat collider**
  (TownFloor 140×140 top y=0.03 — road slab collider မရှိ → seam bump/vibration
  မဖြစ် · user Step 4 အတိုင်း) · wall **±70 h3 t1.2 stone** ×6 segs + corner
  pillars ×4 (±70,±70 3.6m) + gates ×2 (west entry −70,+20 · east T2 +70,−20
  — 12m gap + wood pillars ×2 + labels "West Entry" / "Road to Town 2")
- **Step 2 — Roads 10m flat BoxMesh** — **Roundabout 30m** (0,0): ring disc
  r15 + island r7.5 + fountain base r4 (fountain model = Step 3) · **outer
  loop ±45** (4 slabs + corner tiles ×4 — curve model swap နောက်အဆင့်) ·
  **connectors ×4** (RA↔loop 25m) · **exits**: WIn/EIn (wall↔loop) + WStub/
  EStub **40m outward** · **T3 link** L-connector (EStub 110,−20 → 235,0 →
  EastRoadW) + van_world **NE_Gap** slab (T2RoadEW ↔ NE_LinkNS) — ကားလမ်း
  အသစ်: Town 1 → T3 bridge → T3 grid → NE_Link → NE_Gap → **Town 2** ✓
  (Mountain Road north = orphan — cleanup နောက်အဆင့်) · **crosswalks ×8**
  (RA ၀င်ပေါက် ×4 + loop junction ×4 — stripe 6 ချောင်း = 48 slabs)
- **Zone pads (visual)** — plaza cobble 25×30 @(−27.5,0) · market parking
  24×12 @(28,34) + white slot lines ×5 (shops/houses/fountain/pond =
  Step 3 နောက် turn)
- **Spots v52** — Spot_Market (24.75,32.5 ×1.2) · Spot_Plaza (−27.5,9 ×1.0) ·
  Spot_North (0,−27.5 ×1.0) — world ×2 နှင့် ပေါင်း = 5 ✓
- **Mountains OFF** — env_props `MOUNTAINS_OFF` (white rocks ဖျောက် — checklist
  ①) · horizon ရှင်း
- **Spawn** — Player (2.5,0.15,27) S connector · VanRig (3.5,0.3,24) unchanged ✓
- **Ambient NPCs** — loop ဘေး ±55 + plaza/market/park stands ×12 (GRID
  [−45,0,45] · old ±160 grass မှာ မသွားတော့)
- **Runner v52 — 184 checks ALL PASS** — env_mountains_removed==0 ·
  env_children_clean==0 · town_wall_radius70 · gate_west/east_open (ray) ·
  wall_solid_north/south · t3_link_roads (EastRoadW+NE_Gap) ·
  town_ground_140 · roundabout_30m · outer_loop_8 · connectors_4 ·
  exit_roads_6 · crosswalks_48 · spot_market_meta ×1.2 · truck teleport ×2 →
  Spot_Market · NPC clearance grid v52
- **Lessons** — runner teleport ၂ နေရာ (park + truck) အားလုံး ပြောင်းရ ·
  crosswalk child count = cw × stripes · plaza2 check မှာ park2 scope
- **Files** — scripts/van_city.gd (_v52 builders) · scripts/env_props.gd ·
  scripts/ambient_npcs.gd · scripts/van_world.gd (NE_Gap) · scenes/main.tscn
  (player spawn) · test_van_runner.gd · probe_t52_shots.gd/tscn ·
  shots/t52_01..04
- **Next (Step 3+)** — Urban Street Kit (grab3d) model swap + zones: houses ×8,
  shops ×4-5, fountain, benches, pond + footbridge + gazebo, trees/fences

## v52.1 — Roundabout GLB swap (Urban Street Kit) — Checklist ③ (2026-12-09)

**User guide ①-④ အတိုင်း** — roundabout-light.glb (1k light — 6k အစား user
ရွေး) · runner ALL PASS ✓

- **① Size/Scale** — native bbox **35.4×35.4m** (exits အပါ) · uniform scale
  **0.847 → 30×30m** (guide ရွေးချယ်မှု — 24-32 အတွင်း) · model exit tips = x/z
  **±15** = connector အဆုံး တိတိကျကျ ဆုံး ✓
- **② Position/Rotation** — **(0, 0.02, 0)** center (z-fight ကာကွယ် — guide) ·
  yaw **0** (shot စစ် — exits N/S/E/W = connectors နဲ့ ညီ ✓ 90° မလို)
- **③ Grass/Shrubs** — **ထားစမ်း (guide A)** — center island grass + shrubs +
  corner grass patches လှပြီး map grass နဲ့ မတိုက် (landscaped corner ဖြစ်) ✓ ·
  FountainBase (r4 stone) model island အောက် ဖုံး — fountain model (Step 4) က
  island mound ပေါ် Y≈0.35 မှာ ထားရမည် (note)
- **④ Connection** — exits ~8.5m (scaled) vs connector 10m — width mismatch →
  **connectors x12 အထိ တိုး** (model exit အောက် overlap — seam ဖုံး) ✓ gap မရှိ ·
  **Drive test** — runner ALL PASS (van flat collider top 0.03 ပေါ် — model
  visual သာ · sink/bump မရှိ) ✓
- **Multi-mesh fix** — _kit_get → **merged AABB + tris** (roundabout 10 meshes ·
  မဟုတ်ရင် first-mesh AABB သာ — scale မှားနိုင်)
- **Crosswalk duplicate ဖယ်** — model မှာ ကိုယ်ပိုင် cw ×4 (RA exits) ပါလို့
  flat cw (±18) ×4 ဖယ် — **cw ×8 → ×4 (loop junction ±37 သာ)** · runner
  crosswalks_48 → crosswalks_24
- **Runner v52.1 — ALL PASS** — roundabout_glb (tris≥10000 · 28834) ·
  roundabout_30m == 4 children (+RAModel) · tri_budget_v52 < 65000 (RAModel
  meta ပါ) · cozy_glb_swapped >= 1 · ကျန် 179 checks အတိုင်း
- **Kit inspect data** (urban_kit ×10 — zones stage အတွက်) — segment-straight
  11.8×11.8/4.2k · segment 10×11.8/3.5k · curve-90 23.6/20.8k · t-junction
  11.8/5.6k · 4way 11.8/6.9k · crosswalk 10×11.8/3.8k · dead-end 10/6.1k ·
  street-light 8.16m h/5.3k · planter 1.2m/14.5k (tri များ — သတိ)
- **Files** — assets/models/urban_kit/*.glb ×10 · scripts/van_city.gd (KIT_URBAN
  + _build_roundabout_model + merged _kit_get + connectors 12..40) ·
  test_van_runner.gd · probe_kit_inspect.gd · shots/t52_01..04 (updated)
- **Next (Step ④ zones)** — loop corners curve-90 swap + segment tiles · houses
  ×8 · shops ×4-5 · fountain (island ပေါ်) · benches/street-lights/planters ·
  pond + footbridge + gazebo · trees/fences

## v53 — Step ④ Zones & Props (GLB dress-up) (2026-12-09)

**fountain.glb (user upload) + kit models** — town အလှဆင် · runner ALL PASS ✓

- **Fountain** — island mound ပေါ် (0, 0.30, 0) · native 3.38×3.38×2.18 →
  scale 2.2 → **7.4m × 4.8m tall** · water streams + stone base — shot နဲ့
  Y အတည် (float/clip မရှိ) ✓ · tris 19440 (fancy)
- **Plaza (W pad)** — Shop ×2 (commercial building-a/b · (−34, ±9.5) yaw E ·
  target 7.5 — **fix: z ±7→±9.5 (ConW road z±5 ထဲ ဝင်နေခဲ့)**) · stall +
  parasol + benches ×2 (**fix: road ထဲက ဖယ်**) · planters ×2 · lanterns ×2 ·
  LightS_0 (**fix: (−17.5,0) road အလယ် → pad ထောင့် (−16.8,−6.5) arm road
  ပေါ်**) · fence ×5 (north edge · kenney orange) · Plaza Parking (−27.5, 9)
  ကွင်း ဖယ် ✓
- **Market (SE pad)** — stall-green/red ×2 + carts ×2 + benches ×2 + stools ×2
  + banner (south edge z 38.5 · slot lines ကွင်း) · LightS_1 (17, 34) ✓
- **Houses ×8** — suburban building-type b/d/e/f (north · yaw 0) + i/j/o/q
  (south · yaw PI) — quadrants: NW (−28,−28)(−32,−34) · NE (28,−28)(30,−34) ·
  SW (−19,21)(−33,19) · SE (33,20)(19,21) · target 10.5 (scale ~6-8 · h ~6m) ·
  tree ×1 (behind) + hedge ×2 (front) တစ်အိမ်
- **Park (SW)** — pond water disc r5 (−30,30) procedural blue · rocks ×3 ·
  **gazebo procedural** (base + posts ×4 + cone roof · (−22,33)) · trees ×3 ·
  hedges ×4 · lanterns ×2 ✓
- **Bus stop** — WIn လမ်း တောင်နား (−54, 28) — roof + posts ×2 + back panel +
  bench (stall-bench) procedural shelter ✓
- **Trees ×4** RA exit ထောင့် (±10,±10 — model grass corner ပေါ်) + **×4** loop
  corner (±36,±36)
- **Tri budget** — RAModel 28.8k + fountain 19.4k + houses ~11.3k + shops 2.5k
  + lights 10.6k + props ~8k ≈ **80.5k** → tri_budget_v53 < 100000 ✓ (GLB
  node အားလုံး meta "tris" — runner zone walk နဲ့ ရေတွက်)
- **Runner v53 — ALL PASS** — zones_v53 (>=6 children) · fountain_glb
  (tris≥15000 · center) · houses_8 · shops_2 · market_stalls_4 ·
  street_lights_6 (LightS ×2 + Lantern ×4) · cozy_glb_count → **meta အခြေခံ
  rewrite** (place_glb node အားလုံး tris meta · ~85 props) · ကျန် checks ✓
- **Files** — assets/models/urban_kit/fountain.glb (+import) · van_city.gd
  (_build_zones_v53 + _zone_node + _build_gazebo + _build_zone_* ×5) ·
  probe_t52_shots (+05 fountain / 06 plaza / 07 market / 08 park) ·
  shots/t53_05..08 · zip v53
- **Next (Step ⑤)** — night mode street-light အလင်း (emission) · NPC/cars ×N
  path · Restaurant interior v51 items ပြန်ဖွင့် · sound? · Town 2 (E stub)
  ဆက်

## v53.1 — RAModel ဖျက် (flat RA ပြန်) + Road Curve-90 test (2026-12-09)

**User request** — roundabout model ရဲ့ grass/plants အရောင် မလိုက်ဖတ်လို့
မြင်ရန် ဖယ်ရှားပြီး နဂို flat procedural RA ပြန် · curve test → revert

- **RAModel ဖျက်** — _build_roundabout_model() call+func ဖျက် ·
  roundabout-light.glb (+import) assets က ဖျက် (upload/ backup ရှိ) ·
  flat RA (RARing r15 + RAIsland + FountainBase) နဂိုအတိုင်း ✓
- **Restores** — connectors 15..40 (cmid 27.5/cll 25 · model overlap မလို) ·
  crosswalks ×8 (RA ၀င်ပေါက် ±18 ×4 ပြန်) · fountain y 0.30 → **0.14**
  (FountainBase top 0.14 ပေါ် — shot ✓ ကျကျ)
- **Curve-90 measure (mesh vertices)** — native tile 23.6 · road **10m** ✓
  (band 11.8 incl curbs) · road top y 0.15/base −0.2 (flush pos.y = −0.30) ·
  **left-hand quarter arc** — centerline r 17.7 @ tile NW corner ·
  connection W edge (z +5.9) ↔ N edge (x +5.9)
- **Fit ရလဒ်** — SE (yaw0, center 39.1,39.1) / NW (yaw180, −39.1,−39.1) ✓
  ၂ ထောင့်ပဲ fit · **NE/SW = mirrored လို — rotation နဲ့ မရ** (handedness) ·
  အရောင်/အကျယ်/Y = match ✓ ပေမယ့် **granite margins က flat roads ပေါ်
  ဖြတ်သန်း** (beige stripes — shot အတည်) → **user principle ("မတူရင်
  ကွဲနေလိမ့်မယ်") အတိုင်း revert** — flat corners ×4 ✓
- **Curve နောက် option** — procedural arc corners (quarter-annulus ·
  ASPHALT အရောင် · 10m ✓ · margins မပါ · handedness ရွေးလို့ရ) — နောက်
  turn မှာ လုပ်လို့ရ (user သဘောတူမှ)
- **⚠️ Sandbox recycle incident** — ဒီ turn အစောပိုင်း project files
  အစိတ်စိတ် ပျောက်/roll-back (day_night.gd · van_mode.gd · shaders/ ·
  restaurant GLB များ · test_van_runner.tscn) — **v53 zip backup နဲ့
  အပြည့်အစုံ restore** ပြီး v53.1 patch ပြန် apply ✓ — နောက်ပိုင်း zip
  ချုပ်တိုင်း ဒီ backup သာ အားကိုးရမည်
- **Runner v53.1 — ALL PASS** — roundabout_30m == 3 · outer_loop_8 ·
  crosswalks_48 · fountain_glb (0,·,0) · houses_8 · shops_2 ·
  market_stalls_4 · street_lights_6 · zones_v53 · tri_budget_v53
  (zones ~51.7k < 100k) · ကျန် checks ✓
- **Files** — van_city.gd (RAModel ဖျက် + restores + curve comment) ·
  test_van_runner.gd (checks) · probe_curve_measure.gd ·
  probe_curve_shot.gd/.tscn (fit test) · shots/t531_curve_top.png (model
  top view) · t52_01 aerial / t53_05 fountain (updated)
- **Next** — ① procedural arc corners (တောင်းဆိုပါက) · ② Step ⑤ (night
  lights · NPC · Town 2) · ③ user စိတ်ကြိုက် အခြား ပြင်ဆင်ချက်

## v53.2 — Procedural Arc Corners ×4 (2026-12-09)

**User OK** — "procedural arc corners စမ်း" — kit curve (left-hand arc) အစား
code နဲ့ ဖန်တီး — ထောင့် ၄ လုံး တူညီစွာ rounded

- **_arc_corner() helper** — SurfaceTool fan mesh (quarter-disc · seg 8 ·
  ~24 tris/corner) · ASPHALT const အရောင် (model texture မဟုတ် — flat
  roads နဲ့ 100% တူ) · cull DISABLED (winding မစိုးရိမ်ရ) · meta "arc"
- **Geometry** — quarter-disc r = RW (10m) @ inner corner (±40, ±40) ·
  angle = atan2(sign_z, sign_x) ± 45° (generic — ထောင့် ၄ လုံး ✓) ·
  top y = 0.05 (roads flush) · outer curb rounded · inner corner sharp
  (curb စည်းစနစ်အတိုင်း)
- **Bug fix** — SurfaceTool stray vertex (loop ရှေ့ add_vertex(c) တစ်ခု
  ကြွင်း → triangles ပျက် → sector မမြင်ရ) — ဖျက်ပြီး render ✓
- **Replaces** — LoopC_%d_%d flat corner squares ×4 (name/count တူ —
  outer_loop_8 ✓ ဆက်) — slabs x/z ±45 အထိ + sector က 45..50 arc ဖုံး ·
  arc အပြင်ဘက် tip = grass (rounded look)
- **Runner v53.2 — ALL PASS** — + corner_arcs_4 (meta arc == 4) ·
  ကျန် checks အားလုံး ✓
- **Shots verify** — t532_corner_se.png (SE closeup — arc (50,40)→(40,50)
  ရှင်း · seam မရှိ) · aerial montage ×4 (NW/SW/SE ရှင်း · NE subtle ✓)
- **Files** — van_city.gd (_arc_corner + corner loop) ·
  test_van_runner.gd (corner_arcs_4) · probe_corner_shot.gd/.tscn ·
  patch_v53_2.py
- **Next** — Step ⑤ (night lights · NPC · Town 2) · user စိတ်ကြိုက်

## v53.3 — SE Cozy Corner ×1 — grab3d.com CC0 Models (2026-12-09)

**User** — cozy/stylized ခံစားမှု — grab3d.com model ရှာ · download · စစ် ·
SE ထောင့် အစားထိုးစတင် (残 ၃ ထောင့် နောက်)

- **KitBash stall/cart/banner/bench/stool ×9 ဖယ်** → grab3d CC0 cozy GLB
  ×6 (light version — 1K texture · tri ~50%): cafe-light (pink corner
  café 10.7×10.1m · awning + bistro tables) · flower-shop-light (8×7.2m
  striped front) · market-stall-light ×2 (3.6m fruit crates) ·
  park-bench ×2 · street-planter ×2 · oak-tree-light ×2 — 10 Cz nodes
- **Layout** — cafe (34.6,34.5) yaw+90° front west · flower (19.8,36.2)
  west · stalls z30.4 yaw 0 (front south — walkway ဘက် — NW shot နဲ့
  စစ်ပြီး လှည့်) · benches (27.6, 33.5/36.2) east-face cafe · planters
  stall အစပ် · oak SW grass + cafe နောက် · LightS_1 (26.3,34.8)
  walkway လယ် · buildings coll=true (BoxShape AABB) · ကျန် false
- **Tri** — cozy ~47k (light models) — tri_budget 100k → **200k** (177k
  ကျန် — corner ×3 နောက် ပြန်ညှိ)
- **Runner v53.3 — ALL PASS** — market_stalls_4 → **cozy_market_10** ·
  Rest checks ✓
- **⚠ Sandbox recycle ဆုံးရှုံးမှု ပြန်ဖော်** — test_van_runner.tscn ·
  villagers.gd (ပြန်ရေး — _entries/random_scene/random_animal_scene/
  scene_height API) · villager/animal GLB ×10 (grab3d ပြန် download —
  glTF magic verify ×10) · restaurant GLB ×30 + kenney kits ×4 dir +
  truck_service/menu_data/customer.gd (v53.2 zip မှ restore — v53.3
  patch ဖိုင် van_city/runner/villagers သာ အစားထိုးခံ) · tri budget 200k
- **Shots** — t533_corner_top.png (arc + cafe roof) ·
  t533_corner_angled.png (NW view — facing ✓ cozy style ✓)
- **Files** — van_city.gd (KIT_COZY + _build_zone_market) ·
  test_van_runner.gd · scripts/villagers.gd · assets/models/cozy/ ×6 ·
  patch_v53_3.py/_3b.py/_3c.py · probe_cozy_bounds · probe_corner_shot
- **Next** — SE style နှစ်မြှုပ်ရင် ကျန် ၃ ထောင့် (NW park / NE houses /
  SW plaza) တစ်ခုချင်း အစားထိုး · user OK စောင့်

## v53.4 — Quadrant Plots ×4 Cozy (2026-12-10)

**User** — ထောင့် မဟုတ် — အလယ် fountain ပတ်ပတ်လည် **မြေကွက် ၄ ကွက်**
(ConN/S/E/W connector roads ခွဲထား) ထဲ cozy ပုံစံ ဖြည့် + Kenney
အိမ်များ Cozy ဖြင့် အစားထိုး —

- **Kenney building-type ×8 ဖယ်** → grab3d CC0 cozy house GLB ×4 model ×8:
  cottage-house-light ×2 (4.8k tri) · suburban-family-house ×2 ·
  log-cabin ×2 · townhouse ×2 (narrow 6.2×14.5 — front plot-center
  yaw ±90°) — မြောက်တန်း yaw PI / တောင်တန်း 0.0 (front အလယ်ဆီ)
- **Plot fill** (Hz ×14) — oak-tree ×6 · park-bench ×4 ·
  street-planter ×4 — quadrant အလွတ်နေရာ (NW/NE/SW/SE) — cozy model
  ပြန်သုံး (mesh share) · hedge ×16 + tree-small ×8 (Kenney အစိမ်း)
  ဆက်သုံး
- **Tri** — 540,857 (house GLB ×3 full — texture **size_limit=1024**
  24 .import ဖိုင် — llvmpipe OOM ဖြေရှင်း) — budget → **560k** ·
  အနိမ့် Android ပြဿနာရှိရင် grab3d GLB Optimizer နောက် အသုံးချ်နိုင်
- **Runner — ALL PASS** — cozy_plots_14 အသစ် · houses_8 ✓ (နာမည်
  ဆက်သုံး) · tri_budget 560k
- **⚠ Recycle ထပ်ဖြစ်** — main.tscn (anime_sky မပါ အဟောင်း) revert →
  v53.3 zip မှ project အပြည့် restore → patch_v53_4.py ထပ် run
  (script သိမ်းထားလို့ ချက်ချင်း ပြန်လုပ်နိုင်ခဲ့) · Xvfb restart
- **Shots** — t534_plots_north.png (NE townhouse + NW cottage/log-cabin
  + oaks) · t534_plots_south.png (SW pond/gazebo/townhouse + SE
  log-cabin/suburban/market) — facing ✓ style ✓
- **Files** — van_city.gd (_build_zone_houses) · test_van_runner.gd ·
  assets/models/cozy/ ×4 အသစ် (စုစုပေါင်း 10 GLB) · probe_cozy_bounds ·
  patch_v53_4.py
- **Next** — SE market (v53.3) + plots ×4 (v53.4) ပြီး — လိုအပ်ရင်
  plaza shops / park gazebo ကိုပါ cozy အစားထိုး · user အတည်စောင့်

## v54 Roadmap (plan — 2026-12-10 · ground detail cozy/stylized)

**User feedback** — မြေပြင် flat အစိမ်းရောင် — အသေးစိတ် မကျဘူး →
cozy/stylized ဖြစ်အောင် လိုချင် · model 100-200 အထိ အဆင်ပြေ (proxy)
- grab3d probe အတည် — **hill-segment** ✓ bush ✓ tree-stump ✓
  wooden-fence ✓ picket-fence ✓ road-segment ✓ dirt-road ✓
  (Grass Hex Tile slug — implement ချိန် kit ကနေ ရှာ)
- **Phase A (texture · tri 0)** — grass/asphalt/dirt tileable texture ×3
  (preview: download/ground_texture_preview.png · gen script:
  scripts/gen_ground_textures.py) — 1000×1000 GRASS_PATCH + road slabs
  UV repeat — flat-color ခံစားရှိုး အမြန်ဆုံး
- **Phase B (scatter · MultiMesh)** — bush/tuft/stone/flower ×300-600
  instance — MultiMeshInstance3D (draw call 1-4) — plot + outer meadow —
  +40-80k tris budget
- **Phase C (terrain relief)** — နံရံ အပြင်ဘက် rolling hills (noise
  heightfield ~15k tris) + hill-segment GLB accent (park berm) + dirt
  path ချိတ်
- **Phase D (hex tile accent)** — plaza/fountain paving သီးသန့် zone
  (~36 tile ≈ 40-70k tris) — မြို့တစ်ခုလုံး hex ချမဲ့ accent သီးသန့်
- Constraint notes — tri budget 560k (လက်ရှိ 540k) → phase တစ်ခုကျ
  +30-60k ခွင့်ပြု · GLB texture အားလုံး 1024 limit (OOM အတွေ့အကြောင်း) ·
  model count 100-200 APK size ~200-300MB ဖြစ်နိုင် → လိုအပ်တဲ့မော်ဒယ်
  သီးသန့် ရွေး

## v54_A — Phase A Ground Texture (2026-12-10)

**Done** — flat-color မြေပြင် → **tileable stylized texture** (tri 0
တိုး · Godot StandardMaterial3D **world triplanar** — slab အရွယ်
မတူလည်း world-scale တစ်သမတ်တည်း repeat — per-slab UV မလို)
- `_std_tex(path, tscale)` helper အသစ် — grass_base.png (tile 14m ·
  blotch + ပန်းစက်) → grass/park · road_asphalt.png (tile 6m · speckle
  + worn patch) → asphalt/lot (loop/conners/roundabout/zone pads အားလုံး)
  · dirt_path.png (tile 5m · pebble) → plaza pad (W market square — cozy
  dirt) — textures: assets/textures/ground/ ×3
- **Fix** — `BaseMaterial3D.TEXTURE_REPEAT_ENABLED` enum Godot 4 မရှိ →
  line ဖျက် (`texture_repeat` default true)
- **Runner — ALL PASS** · tri မပြောင်း (texture သာ)
- **Shots** — t54a_ground_close.png (fountain + dirt plaza + texture
  close) · t54a_ground_south.png (မြို့အလုံး texture variation) ✓
- **Next (User OK ပြီးသား အစီအစဉ်)** — Phase B scatter MultiMesh
  (bush/tuft/stone ×300-600 · +40-80k tris) → Phase C outer hills +
  hill-segment · Phase D hex tile plaza accent

## v54_B — Phase B Ground Scatter (2026-12-10)

**Done** — MultiMesh ground scatter (ZoneScatter · draw call ~7) —
- **GLB accents ×11** (~101k real tris) — bush ×1 · tree-stump ×4 ·
  fallen-log ×2 · hay-bale ×1 (meadow) · sunflower ×3 (plots) —
  grab3d (bush·fern·tulip·sunflower·tree-stump·fallen-log·hay-bale
  အားလုံး CC0 · texture 512 limit — OOM fix)
- **Billboard tufts ×520** (2 tris ချင်း ≈ 1k tris သာ!) — မြက်ညှာ ×340
  (0.9m) + ပန်းညှာ ×180 (0.45m · အဖြူ/ဝါ/ပန်းရောင်) — PIL alpha
  texture ×2 (gen_tuft_textures.py) · QuadMesh + ALPHA_SCISSOR +
  BILLBOARD_FIXED_Y + MultiMesh
- Zones — quadrant plots ×4 + outer ring ×4 (±100..320) · keep-out —
  အိမ် ×8 · pond · gazebo · fountain r22 · market/plaza/park pad rects ·
  seed ပုံသေ (deterministic)
- **⚠ သင်ခန်းစာ** — probe tri = vertex/3 undercount ~3.6× (bush real
  11.6k မဟုတ် 3.1k) — `_kit_get` get_faces() နဲ့သာ ယုံ · GLB scatter
  accent နည်းနည်း သာ + density က billboard က ဆောင်
- **Runner — ALL PASS** — tris 643,111 < 660k · scatter_mm_6 n=7 ·
  budget 660k
- **Fixes** — QuadMesh.center_offset = Vector3 (PlaneMesh ကြောင့်
  Vector2 မဟုတ်) · BaseMaterial3D.TEXTURE_REPEAT enum မရှိ (v54_A)
- **Shots** — t54b_scatter_close.png (plot tufts + bush + flower) ·
  t54b_scatter_south.png (meadow hay + tufts) ✓
- **Next** — Phase C outer rolling hills + hill-segment · Phase D hex
  tile entrance · picket-fence plot နားညီ (probe ✓ ရှိပြီးသား)

## v54_C — Phase C Hills + Paths (2026-12-10)

**Done** — မြို့ပြင် rolling hills + dirt paths + hill-segment accent —
- **Terrain** — procedural indexed ArrayMesh 80×80 (±300 · 12.8k tris) ·
  smooth analytic normals · `_mat["grass"]` world-triplanar (slope လည်း
  texture) · HeightMapShape3D **✗** → **ConcavePolygonShape3D trimesh**
  (v54_C.2 fix)
- **Hills ring** — ramp 190→280 · maxf 0.03 flat · edge fade 280→299 ·
  **corner-only (v54_C.3)** — `smoothstep(90,130, min(|x|,|z|))` —
  N/S/E/W axis (SignT1 (12,−252) · T2/T3 roads z−600/x300 · river
  z1200 လမ်းကြောင်း) flat — van_world အကြောင်းကြောင်း မထိ
- **⚠ သင်ခန်းစာ ×2** — ① **HeightMapShape3D က VehicleWheel raycast
  ပျက်** (truck moved=0 + stove body_entered(VehicleBody3D) cascade —
  trimesh နဲ့ ဖြေ) ② world layout — van_world.gd မှာ Town2/T3 roads ·
  river · signs ±(250-1400) ရှိပြီးသား — hills/terrain မချမီ စစ်
- **hill-segment GLB ×2** (real 7.0k tris · (150,215)/(125,195) corner
  flanks) · **dirt-road GLB skip** (real 37.9k — ခေတ်မမီ)
- **Dirt paths ×2** — PathS (0, 61.5 · 3.2×25 loop→south wall) · PathW
  (−58.5, 20 · West Entry gate z=20 အတိုင်း) — `_mat["plaza"]` dirt
  texture (Phase A) ပြန်သုံး
- **Scatter band fix** — outer rects ±320 → flat band 100..145 (hills
  ပေါ် မပေါက်ရ)
- **Runner — ALL PASS** — tri 669,989 < 700k · hills_mesh ✓ ·
  dirt_paths_2 ✓ · drive tests ✓ (moved 2.2m)
- **Shots** — t54c_hills_aerial.png (corner ridges + axes flat) ·
  t54c_ground_south.png ✓
- **Next** — Phase D hex tile entrance + picket-fence · (option) hills
  shape soften / scatter on hills (y=h sampling)

## v54_E — Phase E Reference-Map Lawn (2026-12-10)

**Done** — Brother ပိုstered concept map (Town 1: Cozy Plaza) အောက်ခြေ
မြေပုံစံ — quadrant ×4 ထဲ —
- **Mottled lawn ×4** — `grass_mottle.png` (256 tileable — base
  #9cc069 + darker blobs + pale speckles · image palette) — quadrant
  overlay slabs 35×35 top 0.045 (tri 2 ×4 · world triplanar ×3)
- **Yard paths ×8** — dirt_path texture + pale tint (1.1, 1.04, 0.92)
  — အိမ် ×8 ရဲ့ door ဘက် အတွင်း 1.8×6 strips (top 0.06)
- **Soil beds ×6** — dark tint (0.62, 0.48, 0.36) 1.8×3 patches
  (top 0.055) — plot ထောင့်များ
- **Runner — ALL PASS** — lawn_mottle_4 ✓ yard_paths_8 ✓ soil_beds_6 ✓
  · tri 710,441 < 720k (သုညနီးပါး +40 tris သာ)
- **Overhead verify** — t54e_lawn_overhead.png — reference map နဲ့
  layout တူ (roundabout + loop + quadrant mottle + hex plaza +
  West Entry) ✓
- **⚠ Recycle ဒဏ်ရာ အကြီးဆုံး** — main.tscn (anime မပါ revert) ·
  test_van_runner.tscn ပျောက် · shaders/ dir ပျောက် ·
  **assets/models 805 files ပျောက်** — **zip-diff restore နည်း** —
  `unzip -Z1 zip | sort` vs `find disk | sort` → comm -23 → missing
  list → python zipfile bulk restore — scripts (van_city/runner) က
  ကံကောင်း ရှင်း — lawn patch ဆက်ရှင်း
- **⚠ သင်ခန်းစာ** — ① runner variable name collision — `gd_n` (v51
  ground_detail_removed က ရှိပြီး) — နာမည်အသစ်မထည့်ခင် grep စစ် ·
  ② `_std_tex(path, tscale)` — material helper (2 args · res:// full
  path · triplanar) — texture loader မဟုတ် ③ cwd reset ဖြစ်တတ် —
  godot command တိုင်း absolute --path

## v55 — Terrain Shader + Sky Shader (2026-12-11)

**Done** — Brother ပေးထားတဲ့ Terrain + Sky shaders နှစ်ခုစလုံး ဂိမ်းထဲ
တပ်ဆင်ပြီး — runner ALL PASS · tri 710,441 (မပြောင်းလဲ) —
- **terrain_cozy.gdshader** (အသစ်) — painted ground — အစိမ်းနှစ်မျိုး
  drift · နေကြော မြက်ခြောက် patch · တောအောက်မြေ (hill corners) ·
  မြေကြမ်း/ကျောက်ဖျင် လမ်း · တောင်စောင်း ကျောက် — **paint_map.png
  2048²** (R=sand · G=road · B=forest · A=dry) — van_city road geometry
  အတိအကျ paint (loop ±45 · roundabout r7.5..15 · connectors · gates ·
  T3 link · dirt paths) + rock/path/noise/detail textures (tileable ×4)
  — HillMesh + InnerGrass + OuterGrass ၃ ခုပေါ် (coplanar → shader တူ
  z-fight မြင်မရ) — water Town 1 အပြင် ဖြစ်သဖြင့် height-sand ဖယ် —
  paint.r သုံး —
- **anime_sky.gdshader** (ရေးသစ် — user painted sky algorithm) —
  zenith→horizon gradient · နေ disc + ကျယ် glow · layered drifting
  clouds (နေဘက် အနား တောက် · belly အမှောင်) · ည ကြယ် twinkle · လ disc —
  **day_night.gd uniform API မပြောင်း** (back_color_top/bottom ·
  cloud_color_bright/dark · sun_color · sun_size · glow.a ·
  hor_color_add) — night ကို zenith luminance က တွက် — cloud_noise.png
  bind (day_night._ready) · **cloud_time uniform** — GLES3 sky
  fragment မှာ helper function ထဲ TIME compile မဖြစ် (`time undeclared`
  quirk) → day_night._process က ticks တိုးပေး —
- **Shots verify** — t55_aerial (painted terrain + sand) · t55_westgate
  (day sky clouds + gate sand) · t55_hills (forest floor bands ·
  top-down dark olive) · t55_night (ကြယ် + တိမ် + လ) —
- **⚠ သင်ခန်းစာ** — ① GLES3 sky helper ထဲ TIME → uniform တိုးပေးပြင် ·
  ② headless runner မှာ sky shader compile error မပေါ် (render မှာပေါ်)
  — shot log မှာ စစ် ③ paint R blobs — dirt path G mask က ဖုံး (G>40
  mask) — gate ဝန်းရံ sand အတွက် A channel သုံးလို့ ရသည် —
