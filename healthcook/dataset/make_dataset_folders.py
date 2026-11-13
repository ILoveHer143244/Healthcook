"""Creates the HealthCook dataset folder tree and ingredient_classes.csv.
Run from the PROJECT ROOT (the folder that contains dataset/):  python dataset/make_dataset_folders.py
Safe to re-run: existing folders are kept and an existing ingredient_classes.csv is NEVER overwritten
(you will edit that file: input_mode, ingredient_id, allergen_group)."""
import csv, os

# (category folder, ingredient folder, display name, input_mode)
# input_mode: "detect"    = visually distinct, good candidate for YOLOv8 photos
#             "checklist" = powders/liquids/look-alikes, user taps it in the app
D, C = "detect", "checklist"
ROWS = [
 # Vegetables
 *[("vegetables", f, n, D) for f, n in [
  ("onion","onion"),("garlic","garlic"),("tomato","tomato"),("eggplant","eggplant"),
  ("pechay","pechay"),("cabbage","cabbage"),("carrot","carrot"),("potato","potato"),
  ("sitaw","sitaw (string beans)"),("okra","okra"),("kalabasa","kalabasa (squash)"),
  ("sayote","sayote (chayote)"),("ampalaya","ampalaya (bitter gourd)"),("upo","upo (bottle gourd)"),
  ("sigarilyas","sigarilyas (winged bean)"),("labanos","labanos (radish)"),
  ("kangkong","kangkong (water spinach)"),("malunggay_leaves","malunggay leaves"),
  ("bell_pepper","bell pepper"),("siling_haba","siling haba (long green chili)"),
  ("siling_labuyo","siling labuyo (bird's eye chili)"),("ginger","ginger"),
  ("green_onion","green onion / scallion"),("celery","celery"),("green_papaya","green papaya"),
  ("puso_ng_saging","puso ng saging (banana blossom)"),("corn","corn"),("cucumber","cucumber"),
  ("lettuce","lettuce"),("mustasa","mustasa (mustard greens)"),("gabi","gabi (taro)"),
  ("kamoteng_kahoy","kamoteng kahoy (cassava)"),("kamote","kamote (sweet potato)"),
  ("singkamas","singkamas (jicama)"),("labong","labong (bamboo shoots)"),
  ("alugbati","alugbati (Malabar spinach)"),("saluyot","saluyot (jute leaves)")]],
 # Fruits
 *[("fruits", f, n, D) for f, n in [
  ("banana_saba","banana (saba)"),("banana_lakatan","banana (lakatan)"),("mango","mango"),
  ("calamansi","calamansi"),("lemon","lemon"),("pineapple","pineapple"),
  ("papaya_ripe","papaya (ripe)"),("guava","guava"),("coconut","coconut"),
  ("lanzones","lanzones"),("rambutan","rambutan"),("langka","langka (jackfruit)"),
  ("kaimito","kaimito (star apple)"),("watermelon","watermelon"),("melon","melon"),
  ("dalandan","dalandan"),("santol","santol"),("chico","chico"),("durian","durian"),
  ("avocado","avocado"),("sampalok","sampalok (tamarind)")]],
 # Meat & poultry
 ("meat_poultry","chicken_whole","chicken (whole)",D),
 ("meat_poultry","chicken_breast","chicken breast",D),
 ("meat_poultry","chicken_thigh","chicken thigh",D),
 ("meat_poultry","chicken_feet","chicken feet",D),
 ("meat_poultry","pork_belly","pork belly (liempo)",D),
 ("meat_poultry","pork_ribs","pork ribs",D),
 ("meat_poultry","ground_pork","ground pork",C),
 ("meat_poultry","beef_cubed","beef (cubed)",D),
 ("meat_poultry","ground_beef","ground beef",C),
 ("meat_poultry","beef_shank","beef shank",D),
 ("meat_poultry","oxtail","oxtail",D),
 ("meat_poultry","pork_liver","pork liver",D),
 ("meat_poultry","pork_blood","pork blood",C),
 ("meat_poultry","goat_meat","goat meat",D),
 # Seafood
 *[("seafood", f, n, D) for f, n in [
  ("tilapia","tilapia"),("bangus","bangus (milkfish)"),("galunggong","galunggong"),
  ("tuna","tuna"),("shrimp","shrimp"),("squid","squid"),("crab_alimango","crab (alimango)"),
  ("crab_alimasag","crab (alimasag)"),("mussels_tahong","mussels (tahong)"),
  ("oyster_talaba","oyster (talaba)"),("clams_halaan","clams (halaan)"),
  ("dried_fish","dried fish (tuyo/daing)")]],
 # Rice, grains & noodles
 *[("rice_grains_noodles", f, n, C) for f, n in [
  ("white_rice","white rice"),("malagkit","malagkit (glutinous rice)"),("brown_rice","brown rice"),
  ("oats","oats / oatmeal"),("flour","flour"),("cornstarch","cornstarch (gawgaw)"),
  ("bread_crumbs","bread crumbs"),("bihon","bihon (rice noodles)"),
  ("sotanghon","sotanghon (glass noodles)"),("miki","miki (egg noodles)"),
  ("canton","canton (egg noodle, dried)")]],
 ("rice_grains_noodles","pandesal","pandesal",D),
 # Spices & dry seasonings
 *[("spices_dry_seasonings", f, n, C) for f, n in [
  ("salt","salt"),("ground_pepper","ground pepper"),("whole_peppercorn","whole peppercorn"),
  ("laurel_bay_leaf","laurel / bay leaf"),("turmeric","turmeric"),
  ("achuete","achuete (annatto seeds)"),("star_anise","star anise"),("cumin","cumin"),
  ("paprika","paprika"),("chili_flakes","chili flakes")]],
 # Sauces, condiments & liquids
 *[("sauces_condiments_liquids", f, n, C) for f, n in [
  ("soy_sauce","soy sauce (toyo)"),("vinegar","vinegar (suka)"),("fish_sauce","fish sauce (patis)"),
  ("bagoong_alamang","bagoong alamang (shrimp paste)"),("bagoong_isda","bagoong isda (fermented fish)"),
  ("oyster_sauce","oyster sauce"),("banana_ketchup","banana ketchup"),("cooking_oil","cooking oil"),
  ("gata","gata (coconut milk)"),("peanut_butter","peanut butter"),
  ("tomato_sauce","tomato sauce"),("tomato_paste","tomato paste")]],
 # Dairy & eggs
 ("dairy_eggs","egg","egg",D),
 *[("dairy_eggs", f, n, C) for f, n in [
  ("milk","milk"),("condensed_milk","condensed milk"),("evaporated_milk","evaporated milk"),
  ("cheese","cheese"),("butter","butter")]],
]

root = "dataset"
for cat, folder, _, _ in ROWS:
    os.makedirs(f"{root}/raw_images/{cat}/{folder}", exist_ok=True)
    open(f"{root}/raw_images/{cat}/{folder}/.gitkeep", "a").close()
for extra in ["raw_images/mixed", "cvat_exports", "yolo/images/train", "yolo/images/val",
              "yolo/images/test", "yolo/labels/train", "yolo/labels/val", "yolo/labels/test"]:
    os.makedirs(f"{root}/{extra}", exist_ok=True)
    open(f"{root}/{extra}/.gitkeep", "a").close()

csv_path = f"{root}/ingredient_classes.csv"
if os.path.exists(csv_path):
    print("ingredient_classes.csv already exists - left unchanged")
else:
  with open(csv_path, "w", newline="", encoding="utf-8") as fh:
      w = csv.writer(fh)
      w.writerow(["folder", "category", "display_name", "input_mode", "ingredient_id", "allergen_group"])
      for cat, folder, name, mode in ROWS:
          w.writerow([folder, cat, name, mode, "", ""])

d = sum(1 for r in ROWS if r[3] == D)
print(f"{len(ROWS)} ingredient folders created ({d} detect, {len(ROWS)-d} checklist)")
