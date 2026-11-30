import '../models/detection.dart';
import '../models/ingredient.dart';
import '../models/nutrition.dart';
import '../models/recipe.dart';
import '../models/wellness.dart';

/// SAMPLE DATA so the screens can be built before the backend is ready.
///
/// Text and recipes come from the Figma screens. Ingredient nutrition values are rough
/// USDA FoodData Central figures, used only as placeholders: replace them with PhilFCT values
/// that the dietitian has checked. Later, these lists come from the Node.js API instead.
class DummyData {
  DummyData._();

  // ───────────────────────────── Recipes ─────────────────────────────
  // Put the photos in app/assets/images/recipes/ with the file names below.
  static const List<Recipe> recipes = [
    Recipe(
      id: 1,
      name: 'Grilled Salmon with Asparagus',
      description: 'Salmon seasoned with salt, pepper and calamansi juice, grilled with asparagus and topped with sliced red onion. Ready in about 20 minutes.',
      image: 'grilled_salmon.jpg',
      matchPercent: 92,
      missing: [],
      labels: ['High Protein', 'Omega-3'],
      warnings: [],
      difficulty: 'medium',
      prepMinutes: 20,
      calories: 425,
      servings: 2,
      protein: 34,
      carbs: 12,
      fat: 26,
      fiber: 4,
      sugar: 3,
      sodium: 380,
      rating: 4.8,
      reviewCount: 230,
      likes: 85,
      ingredients: ['Salmon fillet', 'Asparagus', 'Red onion', 'Garlic', 'Olive oil', 'Calamansi', 'Salt', 'Pepper'],
      steps: [
        'Season the salmon with salt, pepper and calamansi juice.',
        'Heat a grill pan with a little olive oil.',
        'Grill the salmon for 4 to 5 minutes on each side.',
        'Grill the asparagus for 3 minutes until bright green.',
        'Serve with sliced red onion on top.',
      ],
    ),
    Recipe(
      id: 2,
      name: 'Asian Chicken Lettuce Wraps',
      description: 'Ground chicken sautéed with garlic, onion and carrot in a little low-sodium soy sauce, then spooned into crisp lettuce leaves. A light meal eaten by hand.',
      image: 'chicken_lettuce_wraps.jpg',
      matchPercent: 88,
      missing: [],
      labels: ['High Protein', 'Low Carb'],
      warnings: [],
      difficulty: 'easy',
      prepMinutes: 20,
      calories: 245,
      servings: 2,
      protein: 24,
      carbs: 9,
      fat: 12,
      fiber: 3,
      sugar: 4,
      sodium: 520,
      rating: 4.6,
      reviewCount: 180,
      likes: 74,
      ingredients: ['Ground chicken', 'Lettuce leaves', 'Garlic', 'Onion', 'Carrot', 'Low-sodium soy sauce'],
      steps: [
        'Saute garlic and onion until soft.',
        'Add the ground chicken and cook until brown.',
        'Add carrot and a little low-sodium soy sauce.',
        'Spoon the filling into lettuce leaves and serve.',
      ],
    ),
    Recipe(
      id: 3,
      name: 'Berry Protein Smoothie Bowl',
      description: 'Berries, yogurt and banana blended until smooth, then topped with oats, chia seeds and fresh berries. A quick breakfast with no cooking.',
      image: 'berry_smoothie_bowl.jpg',
      course: 'Breakfast',
      matchPercent: 80,
      missing: [],
      labels: ['High Protein', 'Breakfast'],
      warnings: [],
      difficulty: 'easy',
      prepMinutes: 10,
      calories: 320,
      servings: 1,
      protein: 20,
      carbs: 45,
      fat: 7,
      fiber: 8,
      sugar: 22,
      sodium: 90,
      rating: 4.7,
      reviewCount: 150,
      likes: 66,
      ingredients: ['Mixed berries', 'Greek yogurt', 'Banana', 'Oats', 'Chia seeds'],
      steps: [
        'Blend the berries, yogurt and banana until smooth.',
        'Pour into a bowl.',
        'Top with oats, chia seeds and fresh berries.',
      ],
    ),
    Recipe(
      id: 4,
      name: 'Mediterranean Quinoa Bowl',
      description: 'Cooked quinoa mixed with tomato, cucumber, onion and chickpeas, dressed with olive oil and lemon juice. Served cool as a filling bowl.',
      image: 'quinoa_bowl.jpg',
      matchPercent: 95,
      missing: [],
      labels: ['Vegetarian', 'High Protein', 'Gluten Free', 'Low Sodium'],
      warnings: [],
      difficulty: 'easy',
      prepMinutes: 20,
      calories: 380,
      servings: 2,
      protein: 15,
      carbs: 52,
      fat: 14,
      fiber: 8,
      sugar: 6,
      sodium: 210,
      rating: 4.5,
      reviewCount: 98,
      likes: 51,
      ingredients: ['Quinoa', 'Tomato', 'Cucumber', 'Red onion', 'Chickpeas', 'Olive oil', 'Lemon'],
      steps: [
        'Cook the quinoa and let it cool.',
        'Chop the tomato, cucumber and onion.',
        'Mix everything with chickpeas, olive oil and lemon juice.',
      ],
    ),
    Recipe(
      id: 5,
      name: 'Lechon',
      description: 'Pork belly (liempo) stuffed with lemongrass, garlic and onion, rubbed with salt and roasted slowly until the skin is crisp. A Filipino party favorite.',
      image: 'lechon.jpg',
      matchPercent: 67,
      missing: ['Whole pig', 'Lemongrass'],
      labels: ['High Protein'],
      warnings: ['Very High in Sodium', 'High Cholesterol', 'High in Saturated Fat'],
      highIn: ['Very High in Sodium', 'High Cholesterol', 'High in Saturated Fat'],
      difficulty: 'hard',
      prepMinutes: 90,
      calories: 2420,
      servings: 1,
      protein: 270,
      carbs: 0,
      fat: 150,
      fiber: 0,
      sugar: 0,
      sodium: 3200,
      rating: 4.9,
      reviewCount: 510,
      likes: 120,
      ingredients: ['Pork belly', 'Lemongrass', 'Garlic', 'Onion', 'Salt', 'Pepper'],
      steps: [
        'Stuff the pork with lemongrass, garlic and onion.',
        'Rub the skin with salt.',
        'Roast slowly until the skin is crisp.',
      ],
    ),
    Recipe(
      id: 6,
      name: 'Bitter Melon Scramble',
      description: 'Thin slices of ampalaya sautéed with garlic, onion and tomato, then scrambled with egg. A quick everyday dish ready in about 10 minutes.',
      image: 'bitter_melon_scramble.jpg',
      matchPercent: 98,
      missing: [],
      labels: ['High Protein', 'Vitamin C', 'Vitamin A', 'Lycopene', 'Iron'],
      warnings: [],
      difficulty: 'medium',
      prepMinutes: 10,
      calories: 140,
      servings: 2,
      protein: 9,
      carbs: 8,
      fat: 8,
      fiber: 3,
      sugar: 4,
      sodium: 300,
      rating: 4.7,
      reviewCount: 204,
      likes: 80,
      ingredients: ['Ampalaya', 'Eggs', 'Tomato', 'Onion', 'Garlic', 'Salt'],
      steps: [
        'Slice the ampalaya thinly and soak in salted water for 10 minutes.',
        'Saute garlic, onion and tomato.',
        'Add the ampalaya and cook for 3 minutes.',
        'Pour in the beaten eggs and stir until set.',
      ],
    ),
    Recipe(
      id: 7,
      name: 'Ampalaya with Eggs',
      description: 'Ampalaya (bitter gourd) cooked with tomato and beaten eggs, seasoned with salt and pepper. A classic Filipino home dish served with rice.',
      image: 'ampalaya_with_eggs.jpg',
      matchPercent: 96,
      missing: [],
      labels: ['Diabetic Friendly', 'High Fiber'],
      warnings: [],
      difficulty: 'medium',
      prepMinutes: 20,
      calories: 180,
      servings: 2,
      protein: 12,
      carbs: 6,
      fat: 11,
      fiber: 4,
      sugar: 3,
      sodium: 350,
      rating: 4.9,
      reviewCount: 412,
      likes: 92,
      ingredients: ['Ampalaya', 'Eggs', 'Tomato (optional)', 'Salt', 'Pepper (powder)'],
      steps: [
        'Slice the ampalaya and remove the seeds.',
        'Rub with salt, leave for 10 minutes, then rinse to reduce bitterness.',
        'Saute the tomato, then add the ampalaya and cook until tender.',
        'Add the beaten eggs and stir gently until cooked.',
        'Season with pepper and serve.',
      ],
    ),
    Recipe(
      id: 8,
      name: 'Oatmeal Champorado',
      description: 'A chocolate oat porridge made with oats, cocoa powder and low-fat milk, sweetened with brown sugar. A lighter take on the classic rice champorado.',
      image: 'oatmeal_champorado.jpg',
      course: 'Breakfast',
      matchPercent: 85,
      missing: [],
      labels: ['High Fiber', 'Heart-Friendly'],
      warnings: [],
      difficulty: 'easy',
      prepMinutes: 15,
      calories: 210,
      servings: 2,
      protein: 7,
      carbs: 36,
      fat: 5,
      fiber: 5,
      sugar: 6,
      sodium: 60,
      rating: 4.6,
      reviewCount: 120,
      likes: 58,
      ingredients: ['Rolled oats', 'Cocoa powder', 'Low-fat milk', 'A little brown sugar'],
      steps: [
        'Boil the oats in water for 5 minutes.',
        'Stir in the cocoa powder.',
        'Add a little sugar and top with milk.',
      ],
    ),
    Recipe(
      id: 9,
      name: 'Overnight Oats with Mango',
      description: 'Oats and chia seeds soaked overnight in low-fat milk and topped with ripe mango. Ready to eat in the morning with no cooking.',
      image: 'overnight_oats_mango.jpg',
      course: 'Breakfast',
      matchPercent: 82,
      missing: [],
      labels: ['High Fiber'],
      warnings: [],
      difficulty: 'easy',
      prepMinutes: 10,
      calories: 290,
      servings: 1,
      protein: 10,
      carbs: 48,
      fat: 6,
      fiber: 6,
      sugar: 18,
      sodium: 70,
      rating: 4.8,
      reviewCount: 96,
      likes: 63,
      ingredients: ['Rolled oats', 'Low-fat milk', 'Chia seeds', 'Ripe mango'],
      steps: [
        'Mix the oats, milk and chia seeds in a jar.',
        'Leave in the fridge overnight.',
        'Top with diced mango before eating.',
      ],
    ),
  ];

  /// Home: "Meals that are good for you".
  static const List<String> goodForYouNames = [
    'Grilled Salmon with Asparagus',
    'Asian Chicken Lettuce Wraps',
    'Berry Protein Smoothie Bowl',
  ];

  /// Home: "Featured Recipes".
  static const List<String> featuredNames = [
    'Grilled Salmon with Asparagus',
    'Ampalaya with Eggs',
    'Mediterranean Quinoa Bowl',
  ];

  // ─────────────────────────── Ingredients ───────────────────────────
  // Put the pictures in app/assets/images/ingredients/ with the file names below.
  static const List<Ingredient> ingredients = [
    Ingredient(
      name: 'Spring Onion',
      description: 'Green onion or scallion (sibuyas na mura), a mild onion herb. Used in many recipes, such as Pancit Palabok and Pancit Malabon.',
      category: 'vegetables',
      image: 'spring_onion.png',
      tags: ['Diabetic Friendly', 'Low Calorie', 'Blood Sugar Control', 'Anti-inflammatory'],
      guide: 'Green onion, spring onion, and scallions are all the same thing. You might find them named '
          'as any of the three in your local shop, but it makes no difference to the end product. '
          "Sometimes they're called the Welsh Onion, but this is quite misleading as they're not from "
          'Wales at all! Scallions originated in Asia, which is part of the reason they\'re so popular '
          'in Chinese cuisine.',
      storageTip: 'Wrap in a damp paper towel and keep in the fridge to keep fresh longer.',
      diabeticTip: 'Excellent for stabilizing blood glucose due to its high fiber and chromium.',
      benefits: [
        HealthBenefit('Boosts Immunity', 'High in Vitamin C to strengthen the body defense system.'),
        HealthBenefit('Anti-Inflammatory', 'Contains powerful antioxidants to reduce cell damage and inflammation.'),
        HealthBenefit('Promotes Bone Health', 'An excellent source of Vitamin K, vital for strong bones.'),
        HealthBenefit('Aids Digestion', 'A good source of dietary fiber for a healthy gut and preventing constipation.'),
      ],
      per100g: Nutrition(calories: 32.72, fat: 0.19, carbs: 7.34, sugar: 2.33, protein: 1.83, sodium: 16, fiber: 2.6),
    ),
    Ingredient(
      name: 'Oil',
      description: 'Cooking oil (mantika), including vegetable, canola, olive and sesame oil. Used in many recipes, such as Pancit Canton and Pancit Palabok.',
      category: 'sauces_condiments_liquids',
      image: 'oil.png',
      tags: ['Use Sparingly'],
      guide: 'Cooking oil adds flavor and helps cook food evenly, but it is very high in calories. '
          'Measure it with a spoon instead of pouring from the bottle.',
      storageTip: 'Keep the bottle closed in a cool, dark place, away from the stove.',
      per100g: Nutrition(calories: 884, fat: 100, carbs: 0, sugar: 0, protein: 0, sodium: 0, fiber: 0),
    ),
    Ingredient(
      name: 'Baking powder',
      description: 'Baking powder, a leavening agent that makes batters rise. Used in Bibingka, Cheese Puto and Chicken Empanada. Very high in sodium.',
      category: 'baking_desserts',
      image: 'baking_powder.png',
      tags: ['High Sodium'],
      guide: 'Baking powder makes batter rise. Only small amounts are used, but it is very high in sodium.',
      storageTip: 'Keep tightly closed and dry. Moisture makes it stop working.',
      per100g: Nutrition(calories: 53, fat: 0, carbs: 27.7, sugar: 0, protein: 0, sodium: 10600, fiber: 0.2),
    ),
    Ingredient(
      name: 'Cabbage',
      description: 'Cabbage (repolyo), a leafy vegetable. Used in many recipes, such as Pancit Canton and Pancit Bihon.',
      category: 'vegetables',
      image: 'cabbage.png',
      tags: ['Diabetic Friendly', 'Low Calorie', 'High Fiber'],
      guide: 'Cabbage (repolyo) is cheap, filling and low in calories. It is used in nilaga, '
          'pancit and lumpia.',
      storageTip: 'Keep the whole head in the fridge, unwashed, in a plastic bag.',
      benefits: [
        HealthBenefit('Aids Digestion', 'Its fiber supports a healthy gut.'),
        HealthBenefit('Rich in Vitamin C', 'Supports the immune system.'),
      ],
      per100g: Nutrition(calories: 25, fat: 0.1, carbs: 5.8, sugar: 3.2, protein: 1.28, sodium: 18, fiber: 2.5),
    ),
    Ingredient(
      name: 'Onion',
      description: 'Onion (sibuyas), red, white or yellow, used in most savory dishes. Used in many recipes, such as Pancit Canton and Pancit Bihon.',
      category: 'vegetables',
      image: 'onion.png',
      tags: ['Low Calorie', 'Anti-inflammatory'],
      guide: 'Onion (sibuyas) is the base of most Filipino dishes, from adobo to sinigang.',
      storageTip: 'Keep in a cool, dry, airy place. Do not store with potatoes.',
      per100g: Nutrition(calories: 40, fat: 0.1, carbs: 9.34, sugar: 4.24, protein: 1.1, sodium: 4, fiber: 1.7),
    ),
    Ingredient(
      name: 'Garlic',
      description: 'Garlic (bawang), cloves used to flavor almost every savory dish. Used in many recipes, such as Pancit Canton and Pancit Bihon.',
      category: 'vegetables',
      image: 'garlic.png',
      tags: ['Heart-Friendly', 'Anti-inflammatory'],
      guide: 'Garlic (bawang) gives flavor without salt, which helps lower the sodium in a dish.',
      storageTip: 'Keep whole bulbs in a dry, airy place. Peeled cloves go in the fridge.',
      per100g: Nutrition(calories: 149, fat: 0.5, carbs: 33.06, sugar: 1, protein: 6.36, sodium: 17, fiber: 2.1),
    ),
    Ingredient(
      name: 'Eggplant',
      description: 'Eggplant (talong), a long purple vegetable. Used in Beef Kare-Kare, Eggplant Omelet and Shrimp Sinigang.',
      category: 'vegetables',
      image: 'eggplant.png',
      tags: ['Diabetic Friendly', 'Low Calorie', 'High Fiber'],
      guide: 'Eggplant (talong) is used in tortang talong, pinakbet and ensalada.',
      storageTip: 'Keep in the fridge and use within a few days.',
      per100g: Nutrition(calories: 25, fat: 0.18, carbs: 5.88, sugar: 3.53, protein: 0.98, sodium: 2, fiber: 3),
    ),
    Ingredient(
      name: 'Bell pepper',
      description: 'Green bell pepper (siling bell), a mild crunchy vegetable. Used in Pancit Cabagan, Pork Caldereta and Pork Mechado.',
      category: 'vegetables',
      image: 'bell_pepper.png',
      tags: ['Low Calorie', 'Rich in Vitamin C'],
      guide: 'Bell peppers add color and sweetness to stir-fries, menudo and kaldereta.',
      storageTip: 'Keep unwashed in the fridge vegetable drawer.',
      per100g: Nutrition(calories: 31, fat: 0.3, carbs: 6.03, sugar: 4.2, protein: 0.99, sodium: 4, fiber: 2.1),
    ),
    Ingredient(
      name: 'Ampalaya',
      description: 'Bitter melon (ampalaya), a bumpy green vegetable with a bitter taste. Used in Pinakbet and Dinengdeng.',
      category: 'vegetables',
      image: 'ampalaya.png',
      tags: ['Diabetic Friendly', 'Low Calorie', 'Blood Sugar Control'],
      guide: 'Ampalaya (bitter melon) is known in Filipino homes for helping manage blood sugar. '
          'Salting and rinsing the slices reduces the bitterness.',
      storageTip: 'Keep in the fridge in a paper bag and use within 3 to 5 days.',
      diabeticTip: 'A good vegetable to add to meals, but it does not replace diabetes medicine.',
      per100g: Nutrition(calories: 17, fat: 0.17, carbs: 3.7, sugar: 1.95, protein: 1, sodium: 5, fiber: 2.8),
    ),
    Ingredient(
      name: 'Egg',
      allergens: ['egg'],
      description: 'Chicken egg (itlog), fresh or hard-boiled. Used in many recipes, such as Pancit Palabok and Pancit Malabon.',
      category: 'dairy_eggs',
      image: 'egg.png',
      tags: ['High Protein'],
      guide: 'Eggs are an affordable source of protein and go well with vegetables like ampalaya.',
      storageTip: 'Keep in the fridge in their carton.',
      per100g: Nutrition(calories: 143, fat: 9.51, carbs: 0.72, sugar: 0.37, protein: 12.56, sodium: 142, fiber: 0),
    ),
    Ingredient(
      name: 'Tomato',
      description: 'Tomato (kamatis), a juicy red fruit used as a vegetable. Used in many recipes, such as Squid Adobo and Pork Sinigang.',
      category: 'vegetables',
      image: 'tomato.png',
      tags: ['Low Calorie', 'Rich in Lycopene'],
      guide: 'Tomato (kamatis) adds sourness and color to sinigang, sarsiado and ginisa dishes.',
      storageTip: 'Keep at room temperature until ripe, then in the fridge.',
      per100g: Nutrition(calories: 18, fat: 0.2, carbs: 3.89, sugar: 2.63, protein: 0.88, sodium: 5, fiber: 1.2),
    ),
  ];

  /// Recipe Library: "Popular Ingredients".
  static const List<String> popularIngredientNames = [
    'Spring Onion',
    'Oil',
    'Baking powder',
    'Cabbage',
    'Onion',
    'Garlic',
    'Eggplant',
    'Bell pepper',
  ];

  // ───────────────────────────── Scanner ─────────────────────────────
  /// What the scanner "found" in the sample photo (assets/images/scan_sample.jpg).
  static const List<Detection> detections = [
    Detection(name: 'Ampalaya', confidence: 0.99),
    Detection(name: 'Egg', confidence: 0.98),
    Detection(name: 'Tomato', confidence: 0.98),
    Detection(name: 'Onion', confidence: 0.97),
    Detection(name: 'Garlic', confidence: 0.95),
  ];

  /// Recipes found from the scan, best match first.
  static const List<String> scanResultNames = ['Bitter Melon Scramble', 'Ampalaya with Eggs', 'Lechon'];

  // ───────────────────────────── Wellness ─────────────────────────────
  // Organ pictures go in app/assets/images/organs/.
  static const ConditionGuide diabetes = ConditionGuide(
    name: 'Diabetes',
    emoji: '🩸',
    tagline: 'Manage blood sugar through smart food choices',
    tip: 'Eat ampalaya and monggo regularly. Choose brown rice or smaller portions of rice, '
        'and avoid sugary drinks.',
    guideSubtitle: 'Learn how Filipino food supports your body to manage blood sugar.',
    goodFoods: [
      FoodTip('🥒', 'Ampalaya (Bitter Melon)', 'Lowers blood sugar naturally'),
      FoodTip('🫘', 'Monggo (Mung Beans)', 'High fiber slows glucose absorption'),
      FoodTip('🐟', 'Tilapia (Grilled Fish)', 'Lean protein, no sugar spike'),
      FoodTip('🌿', 'Malunggay (Moringa)', 'Rich in fiber and antioxidants'),
      FoodTip('🥬', 'Kangkong (Water Spinach)', 'Low-calorie, high-fiber greens'),
    ],
    avoidFoods: [
      FoodTip('🍖', 'Lechon (Roasted Pork)', 'High saturated fat raises insulin resistance'),
      FoodTip('🍗', 'Adobo (Soy-marinated)', 'High sodium and sugar marinade spikes glucose'),
      FoodTip('🍚', 'Sinangag (Fried Rice)', 'Refined starch causes rapid blood sugar rise'),
      FoodTip('🍡', 'Kakanin (Rice Cakes)', 'Sugary and starchy'),
      FoodTip('🥤', 'Soft drinks', 'Added sugar raises blood glucose quickly'),
    ],
    organs: [
      Organ('Pancreas', 'pancreas.png', 'Produces insulin to regulate blood glucose.'),
      Organ('Heart & Blood Vessels', 'heart.png', 'Supports circulation, crucial for managing diabetes.'),
      Organ('Kidneys', 'kidneys.png', 'Filters waste; extra careful with high blood sugar.'),
      Organ('Eyes', 'eyes.png', 'Protecting vision from high glucose levels.'),
    ],
    categories: [
      HealthCategory(
        emoji: '🩸',
        title: 'Low-Glycemic Filipino Meals',
        pageTitle: 'Low-Glycemic Filipino Meals',
        description: "Dishes with low-GI ingredients that don't spike blood sugar.",
        intro: 'Recommended dishes that release sugar slowly into the blood.',
        recipeNames: ['Ampalaya with Eggs', 'Bitter Melon Scramble', 'Mediterranean Quinoa Bowl', 'Asian Chicken Lettuce Wraps'],
      ),
      HealthCategory(
        emoji: '🥗',
        title: 'High-Fiber Veggies',
        pageTitle: 'High-Fiber Veggie Recipes',
        description: 'Filipino vegetable dishes that help stabilize glucose.',
        intro: 'Recommended dishes to help stabilize your blood sugar.',
        recipeNames: ['Ampalaya with Eggs', 'Bitter Melon Scramble', 'Mediterranean Quinoa Bowl', 'Oatmeal Champorado'],
      ),
      HealthCategory(
        emoji: '❤️',
        title: 'Heart-Healthy Protein',
        pageTitle: 'Heart-Healthy Protein',
        description: 'Grilled or stewed fish and lean meats for diabetes.',
        intro: 'Lean protein dishes that are kind to your heart and blood sugar.',
        recipeNames: ['Grilled Salmon with Asparagus', 'Asian Chicken Lettuce Wraps', 'Ampalaya with Eggs', 'Berry Protein Smoothie Bowl'],
      ),
      HealthCategory(
        emoji: '🍪',
        title: 'Sugar-Free Traditional Treats',
        pageTitle: 'Sugar-Free Traditional Treats',
        description: 'Guilt-free versions of classic snacks.',
        intro: 'Lighter versions of Filipino favorites with less added sugar.',
        recipeNames: ['Oatmeal Champorado', 'Overnight Oats with Mango', 'Berry Protein Smoothie Bowl', 'Mediterranean Quinoa Bowl'],
      ),
    ],
    risks: [
      HealthRisk(
        title: 'High Blood Pressure',
        medicalName: 'Hypertension',
        summary: 'Frequently occurs alongside diabetes, putting extra pressure on blood vessels.',
        whatIsIt: 'A common diabetes-related complication where high blood sugar levels damage blood vessels '
            'and arteries, causing them to stiffen and force the heart to work harder to pump blood, '
            'increasing blood pressure.',
        recommendedFoods: _riskFoods,
      ),
      HealthRisk(
        title: 'Heart Disease',
        medicalName: 'Cardiovascular',
        summary: 'Increased risk of heart problems due to the long-term effects of high blood sugar on circulation.',
        whatIsIt: 'Over time, high blood sugar can damage the blood vessels and nerves that control the heart, '
            'which raises the chance of heart attack and stroke.',
        recommendedFoods: _riskFoods,
      ),
      HealthRisk(
        title: 'Kidney Disease',
        medicalName: 'Nephropathy',
        summary: "Impairment in the kidney's ability to filter waste properly due to sustained high glucose levels.",
        whatIsIt: 'High blood sugar can damage the small filters in the kidneys, so waste builds up in the body.',
        recommendedFoods: _riskFoods,
      ),
      HealthRisk(
        title: 'Vision Problems',
        medicalName: 'Retinopathy',
        summary: 'Risk to eyesight caused by damage to the small blood vessels in the eyes.',
        whatIsIt: 'High blood sugar can damage the tiny blood vessels at the back of the eye, which can blur '
            'or reduce vision.',
        recommendedFoods: _riskFoods,
      ),
      HealthRisk(
        title: 'Nerve Damage',
        medicalName: 'Neuropathy',
        summary: 'Numbness or pain in the hands and feet caused by damaged nerves.',
        whatIsIt: 'High blood sugar can injure nerves, most often in the feet and legs, causing tingling, '
            'pain or loss of feeling.',
        recommendedFoods: _riskFoods,
      ),
      HealthRisk(
        title: 'High Cholesterol',
        medicalName: 'Dyslipidemia',
        summary: 'Abnormal blood fat levels that further increase cardiovascular risk.',
        whatIsIt: 'Diabetes often comes with high "bad" cholesterol and triglycerides, which can clog '
            'blood vessels.',
        recommendedFoods: _riskFoods,
      ),
    ],
    practices: [
      HealthPractice('Exercise Daily', 'Walk or engage in physical activity for at least 30 minutes daily to help lower blood sugar.'),
      HealthPractice('Take Medications', 'Take prescribed diabetes medication or insulin strictly on schedule.'),
      HealthPractice('Proper Hydration', 'Drink 8 glasses of water daily and avoid sugary beverages.'),
      HealthPractice('Quality Sleep', 'Aim for 7 to 8 hours of quality rest and manage daily stress levels.'),
    ],
  );

  static const List<String> _riskFoods = [
    'Leafy Greens',
    'Berries',
    'Oats',
    'Salmon',
    'Dark Leafy Green',
    'Chia Seeds',
    'Ampalaya w Eggs',
    'Garlic',
  ];

  static const List<WellnessFood> wellnessFoods = [
    WellnessFood(
      chipLabel: 'Leafy Greens',
      name: 'Leafy Greens',
      emoji: '🥬',
      goodFor: 'Blood Pressure',
      whyItHelps: 'Rich in potassium and fiber, which help balance sodium and support healthy blood pressure.',
      dishes: ['Asian Chicken Lettuce Wraps', 'Mediterranean Quinoa Bowl'],
    ),
    WellnessFood(
      chipLabel: 'Berries',
      name: 'Berries',
      emoji: '🫐',
      goodFor: 'Heart',
      whyItHelps: 'Full of antioxidants and fiber, with less sugar than most fruits.',
      dishes: ['Berry Protein Smoothie Bowl'],
    ),
    WellnessFood(
      chipLabel: 'Oats',
      name: 'Oatmeal',
      emoji: '🥣',
      goodFor: 'Heart',
      whyItHelps: 'Rich in beta-glucan fiber that lowers LDL cholesterol and supports heart health.',
      dishes: ['Oatmeal Champorado', 'Overnight Oats with Mango'],
    ),
    WellnessFood(
      chipLabel: 'Salmon',
      name: 'Salmon',
      emoji: '🐟',
      goodFor: 'Heart',
      whyItHelps: 'A source of omega-3 fats that support the heart and blood vessels.',
      dishes: ['Grilled Salmon with Asparagus'],
    ),
    WellnessFood(
      chipLabel: 'Dark Leafy Green',
      name: 'Dark Leafy Greens',
      emoji: '🥦',
      goodFor: 'Kidneys',
      whyItHelps: 'Malunggay and kangkong give vitamins and fiber with very few calories.',
      dishes: ['Mediterranean Quinoa Bowl'],
    ),
    WellnessFood(
      chipLabel: 'Chia Seeds',
      name: 'Chia Seeds',
      emoji: '🌱',
      goodFor: 'Heart',
      whyItHelps: 'High in fiber and omega-3, which help keep blood sugar steady.',
      dishes: ['Overnight Oats with Mango', 'Berry Protein Smoothie Bowl'],
    ),
    WellnessFood(
      chipLabel: 'Ampalaya w Eggs',
      name: 'Ampalaya with Eggs',
      emoji: '🥒',
      goodFor: 'Pancreas',
      whyItHelps: 'Ampalaya is low in calories and high in fiber; eggs add protein without sugar.',
      dishes: ['Ampalaya with Eggs', 'Bitter Melon Scramble'],
    ),
    WellnessFood(
      chipLabel: 'Garlic',
      name: 'Garlic',
      emoji: '🧄',
      goodFor: 'Heart',
      whyItHelps: 'Adds flavor without salt and may help support healthy blood pressure.',
      dishes: ['Grilled Salmon with Asparagus', 'Bitter Melon Scramble'],
    ),
  ];

  // ───────────────────────────── Lookups ─────────────────────────────
  static Recipe? recipeNamed(String name) {
    for (final r in recipes) {
      if (r.name == name) return r;
    }
    return null;
  }

  static List<Recipe> recipesNamed(List<String> names) => names.map(recipeNamed).whereType<Recipe>().toList();

  static Ingredient? ingredientNamed(String name) {
    final lower = name.toLowerCase();
    for (final i in ingredients) {
      if (i.name.toLowerCase() == lower) return i;
    }
    return null;
  }

  static List<Ingredient> ingredientsNamed(List<String> names) =>
      names.map(ingredientNamed).whereType<Ingredient>().toList();

  static WellnessFood? foodWithChip(String chipLabel) {
    for (final f in wellnessFoods) {
      if (f.chipLabel == chipLabel) return f;
    }
    return null;
  }
}
