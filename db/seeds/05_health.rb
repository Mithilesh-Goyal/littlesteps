# Every health guide follows the same six sections. No medicine names or doses — by design.
def health(title, min, max, summary, what:, causes:, home:, avoid:, doctor:, emergency:)
  body = <<~MD
    ## 1. What is it?
    #{what}

    ## 2. Possible common causes
    #{causes.map { |c| "- #{c}" }.join("\n")}

    ## 3. What parents can do at home
    #{home.map { |c| "- #{c}" }.join("\n")}

    ## 4. What to avoid
    #{avoid.map { |c| "- #{c}" }.join("\n")}

    ## 5. When to consult a paediatrician
    #{doctor.map { |c| "- #{c}" }.join("\n")}

    ## 6. 🚨 Emergency warning signs
    Go to the nearest hospital or call 108/112 immediately if:
    #{emergency.map { |c| "- #{c}" }.join("\n")}

    > This guide is for general education. It is not a diagnosis and does not replace your doctor. Do not give any medicine without your doctor's advice on the right medicine and dose for your child's age and weight.
  MD
  article "common-illnesses", "health_guide", title, min, max, summary, body
end

health "Fever in children", 0, 144, "How to care for a child with fever and when to worry.",
  what: "Fever is a rise in body temperature (usually 38°C / 100.4°F or higher). It is a sign the body is fighting something — most often a viral infection — rather than an illness itself.",
  causes: [ "Viral infections like colds, flu, throat infections", "Bacterial infections (ear, throat, urine, chest)", "After vaccination (usually mild, 1–2 days)", "Teething rarely causes more than a slight temperature rise" ],
  home: [ "Measure temperature with a thermometer and note the reading and time.", "Keep your child comfortable in light clothing and a well-ventilated room.", "Offer fluids often — breast milk, ORS, water, soups.", "Let them rest. Lukewarm sponging may comfort but isn't required.", "Ask your doctor which fever medicine, if any, is right and the exact dose for your child's age and weight." ],
  avoid: [ "Cold water baths, ice, or alcohol rubs", "Bundling up in thick blankets", "Aspirin in children", "Giving leftover or adult medicines, or doubling doses", "Antibiotics without a doctor's prescription" ],
  doctor: [ "Any fever in a baby under 3 months — same day", "Fever lasting more than 2–3 days, or returning after a gap", "Child is unusually sleepy, irritable, or refuses fluids", "Rash, ear pain, painful urination, or sore throat with fever", "Child has a long-term illness or you are worried" ],
  emergency: [ "Fever in a baby under 3 months", "Stiff neck, severe headache, or sensitivity to light", "Rash that doesn't fade when pressed", "Difficulty breathing, bluish lips", "Seizure/fit, very hard to wake, or limp and floppy", "Signs of dehydration: no urine for 8+ hours, no tears, sunken eyes" ]

health "Cold and cough", 0, 144, "Caring for a runny nose, blocked nose and cough.",
  what: "Colds are viral infections of the nose and throat. Children can get 6–8 a year. Most settle in 7–10 days; a cough may linger longer.",
  causes: [ "Common cold viruses, flu or RSV", "Dust, smoke or allergy triggers", "Dry air or sudden weather change" ],
  home: [ "Offer breast milk or plenty of warm fluids.", "Saline nasal drops followed by gentle suction for babies; nasal saline spray for older children.", "Raise the head of the cot slightly via a rolled towel under the mattress (not pillows for babies).", "Keep air clean: no smoke, incense or strong fumes near the child.", "Honey with warm water can soothe cough only for children over 12 months." ],
  avoid: [ "Cough and cold syrups or decongestants in young children unless prescribed", "Honey under 12 months", "Smoke exposure, mosquito coils, strong perfumes", "Steam inhalation — burn risk; avoid face-level steam" ],
  doctor: [ "Baby under 3 months with cold or cough", "Cough longer than 2–3 weeks, or worsening after improving", "Fever for more than 3 days", "Wheezing, repeated night cough, or ear pain", "Poor feeding or fewer wet nappies" ],
  emergency: [ "Fast, laboured or noisy breathing, chest pulling in with each breath", "Bluish lips or face", "Cannot speak, feed or cry due to breathlessness", "Barking cough with high-pitched noise on breathing in (stridor)", "Child is drowsy and hard to wake" ]

health "Constipation in children", 0, 144, "Hard, painful or infrequent stools.",
  what: "Constipation means stools that are hard, dry or painful to pass, or fewer than usual for your child. Breastfed babies can go several days without stools and still be fine if the stool is soft.",
  causes: [ "Low fibre or low fluid intake", "Starting solids or switching formula", "Holding stool because of pain or toilet fear", "Less activity", "Rarely, a medical condition" ],
  home: [ "Offer more water and fibre: fruits (papaya, pear, prune), vegetables, whole grains, dal.", "For babies on solids, give pureed pear or papaya.", "Gentle tummy massage and bicycle leg movements.", "Regular toilet sitting after meals for toilet-trained children, with a footstool.", "Praise and calm — avoid pressure." ],
  avoid: [ "Giving laxatives, enemas or suppositories without medical advice", "Too much milk or processed snacks", "Scolding about toilet accidents" ],
  doctor: [ "Blood on the stool or a crack near the anus", "Severe tummy pain, vomiting or swollen belly", "Constipation lasting more than 2 weeks", "Poor appetite or weight loss", "Soiling or leaking between hard stools" ],
  emergency: [ "Severe or constant tummy pain with a hard swollen belly", "Green or bile-coloured vomiting", "Blood-stained vomit or lots of blood in stool", "Newborn who didn't pass first stool within 48 hours" ]

health "Diarrhoea in children", 0, 144, "Loose stools — preventing dehydration is the priority.",
  what: "Diarrhoea is three or more loose or watery stools in a day. It is usually caused by an infection and the main danger is dehydration.",
  causes: [ "Viral or bacterial stomach infections", "Contaminated water or food", "Food intolerance or after antibiotics", "Poor handwashing" ],
  home: [ "Continue breastfeeding or usual feeds.", "Give ORS (oral rehydration solution) as directed on the pack — little and often. Ask your doctor about zinc.", "Offer light foods like rice, banana, dal water, curd once appetite returns.", "Wash hands with soap after nappy changes and before feeding; boil or filter drinking water." ],
  avoid: [ "Giving anti-diarrhoea medicines or antibiotics without a doctor's advice", "Fruit juices and fizzy drinks", "Stopping feeds or fasting the child", "Homemade salt-sugar mixes made without exact measurements" ],
  doctor: [ "Baby under 6 months with diarrhoea", "Diarrhoea lasting more than 2 days, or blood or mucus in stool", "Fever with diarrhoea", "Vomiting along with diarrhoea", "Child is very thirsty or passing little urine" ],
  emergency: [ "Signs of severe dehydration: sunken eyes or soft spot, no tears, very dry mouth, no urine for 8 hours", "Very drowsy, limp or hard to wake", "Repeated vomiting and cannot keep fluids down", "Blood in stool with severe tummy pain" ]

health "Vomiting in children", 0, 144, "Spit-up versus vomiting and keeping hydrated.",
  what: "Vomiting is forceful emptying of the stomach. Spitting up small amounts after feeds is common and normal in babies.",
  causes: [ "Stomach viruses and food infections", "Overfeeding or swallowing air", "Cough, infection or reflux", "Motion sickness", "Rarely, blockages or serious illness" ],
  home: [ "Rest the stomach for 15–30 minutes, then offer tiny, frequent sips of ORS or breast milk.", "Stay upright after feeds.", "Reintroduce simple foods once vomiting settles.", "Watch urine output and alertness." ],
  avoid: [ "Giving anti-vomiting medicines without medical advice", "Large volumes quickly", "Forcing food", "Fruit juice or fizzy drinks" ],
  doctor: [ "Vomiting that lasts more than 24 hours", "Vomiting with fever, diarrhoea or tummy pain", "Baby under 6 months who vomits repeatedly", "Poor urine output or refusing all fluids", "Vomiting after a fall or head injury" ],
  emergency: [ "Green or bloody vomit", "Projectile vomiting in a young baby after every feed", "Swollen or hard belly, severe pain", "Signs of dehydration or drowsiness", "Possible poisoning or swallowed object" ]

health "Stomach pain in children", 2, 144, "Mild pains versus pains that need a doctor.",
  what: "Tummy pain is common in children and is usually mild — from gas, constipation, or a stomach bug.",
  causes: [ "Constipation or gas", "Stomach infection", "Eating too fast or food intolerance", "Anxiety or stress", "Urine infection", "Rarely appendicitis or other surgical causes" ],
  home: [ "Let your child rest and sip water or warm fluids.", "A warm (not hot) compress over the tummy.", "Check when they last passed stool; encourage toilet time.", "Offer light food as pain eases." ],
  avoid: [ "Giving painkillers or laxatives without advice", "Heavy, oily or spicy meals during pain", "Dismissing pain that keeps returning" ],
  doctor: [ "Pain lasting more than a day or recurring often", "Pain with fever, vomiting or burning urine", "Weight loss or poor growth", "Pain that wakes the child at night" ],
  emergency: [ "Severe pain that makes the child double over or refuse to move", "Pain concentrated in the lower right belly", "Hard, swollen or very tender belly", "Blood in stool or vomit, or green vomit", "Pain after a blow to the belly" ]

health "Gas problems in babies", 0, 12, "Wind, bloating and gassy discomfort.",
  what: "Gas is air in the digestive tract. Babies swallow air during feeding and crying, and their digestion is still maturing.",
  causes: [ "Swallowing air during feeds or crying", "Fast feeding or poor latch", "Constipation", "Sometimes food sensitivity (ask your doctor before changing diet)" ],
  home: [ "Burp during and after feeds.", "Check latch or bottle teat flow; keep baby upright for feeding.", "Bicycle-leg movements and gentle clockwise tummy massage.", "Tummy time while awake and supervised.", "Hold baby upright after feeds for 10–15 minutes." ],
  avoid: [ "Gripe water, herbal mixtures and drops unless your doctor advises", "Overfeeding or frequent formula switching", "Tight nappies or clothes around the tummy" ],
  doctor: [ "Persistent crying or poor feeding", "Vomiting, blood in stool or fever", "Poor weight gain", "Baby seems in constant pain" ],
  emergency: [ "Swollen, hard belly with repeated green vomiting", "No stool and no gas passed with bloating", "Limp, pale or unresponsive baby", "Blood in stool" ]

health "Teething discomfort", 4, 30, "Gum soreness and what really helps.",
  what: "Teething is the arrival of baby teeth, usually from about 6 months. It can make gums sore and swollen.",
  causes: [ "Natural tooth eruption", "Drooling and chewing may follow" ],
  home: [ "Clean chilled teether or a clean wet cloth to bite on.", "Gentle gum massage with a clean finger.", "Wipe drool to prevent skin rash; apply a plain barrier cream if advised.", "Extra cuddles and distraction." ],
  avoid: [ "Teething gels with unapproved ingredients — ask your doctor first", "Amber necklaces or anything hung around the neck", "Honey or sugary rubs", "Frozen teethers directly on gums" ],
  doctor: [ "High fever, diarrhoea, or vomiting (not caused by teething)", "Refusal to feed for more than a day", "Swollen face or pus in the gums" ],
  emergency: [ "Fever with lethargy, rash or breathing difficulty", "Signs of dehydration", "Choking on a teether or object — call emergency services" ]

health "Skin rashes in children", 0, 144, "Common rashes and when they need attention.",
  what: "Rashes are changes in the skin's colour or texture. Many are harmless, such as heat rash, nappy rash or mild eczema.",
  causes: [ "Heat and sweating", "Wet nappies or friction", "Eczema or dry skin", "Allergies to food, soap, fabric or insect bites", "Viral infections (many cause rashes with fever)", "Fungal or bacterial skin infections" ],
  home: [ "Keep skin clean, cool and dry; dress in loose cotton.", "Use fragrance-free moisturiser for dry or eczema-prone skin.", "Nappy-free time for nappy rash.", "Trim nails to reduce scratching.", "Take a photo — it helps your doctor, even in a chat consultation." ],
  avoid: [ "Steroid creams or home remedies without advice", "Harsh soaps, perfumes, talc", "Scratching or popping blisters", "Tight or synthetic clothing" ],
  doctor: [ "Rash lasting more than a few days or spreading", "Rash with fever or unwell child", "Blisters, oozing, honey-coloured crusts, or severe itching", "Rash after starting a new medicine or food" ],
  emergency: [ "Rash that doesn't fade when pressed with a glass", "Swelling of lips, face or tongue, or difficulty breathing", "Rash with high fever, stiff neck or drowsiness", "Skin peeling or widespread blistering" ]

health "Allergies in children", 0, 144, "Food, skin and respiratory allergies — recognise and respond.",
  what: "An allergy is when the immune system overreacts to something harmless, like a food, dust, pollen or an insect sting. Reactions range from mild to life-threatening.",
  causes: [ "Foods — milk, egg, peanuts, nuts, wheat, soy, fish", "Dust mites, pollen, pets", "Insect bites, medicines" ],
  home: [ "Note what your child ate or touched before symptoms; keep a diary.", "Introduce new foods one at a time and early rather than delaying, as advised by your doctor.", "Read ingredient labels.", "Keep the home clean and dust-free for respiratory allergies.", "Tell schools and caregivers about any known allergy." ],
  avoid: [ "Known trigger foods or products", "Trying allergy tests or elimination diets without medical guidance", "Giving antihistamines or other medicines without advice" ],
  doctor: [ "Hives, swelling, vomiting or diarrhoea after eating", "Eczema that is severe or not improving", "Repeated wheeze or night cough", "Suspected food allergy before introducing a trigger food" ],
  emergency: [ "Swollen lips, tongue or face", "Difficulty breathing, wheeze or throat tightness", "Repeated vomiting, dizziness, faintness or pale limp child after eating or a sting", "Hives spreading with any breathing or swallowing trouble" ]

health "Poor appetite in children", 6, 144, "When fussy eating is normal and when to check.",
  what: "Many healthy children eat less than parents expect, especially after age one. Appetite varies from meal to meal and day to day.",
  causes: [ "Slower growth after infancy", "Too much milk, juice or snacks", "Illness or teething", "Tiredness or distractions", "Iron deficiency or other medical causes" ],
  home: [ "Keep regular meal and snack times; no grazing.", "Offer small portions of nutritious foods; let the child ask for more.", "Make mealtimes pleasant, with family and without screens.", "Limit milk to the recommended amount." ],
  avoid: [ "Forcing, bribing or punishing", "Constant snack or juice offers", "Distraction feeding with screens" ],
  doctor: [ "Weight loss or flat growth", "Very limited food variety", "Poor appetite with tiredness, pallor or frequent illness", "Pain, gagging or vomiting with meals" ],
  emergency: [ "Refusing all fluids with signs of dehydration", "Choking episodes or inability to swallow", "Extreme drowsiness, vomiting or breathing difficulty with refusal to eat" ]

health "Sleep problems in children", 0, 144, "Night waking, bedtime battles and short naps.",
  what: "Sleep problems include trouble falling asleep, frequent night waking, early waking, or resisting bedtime. Needs change with age.",
  causes: [ "Inconsistent routine", "Hunger, discomfort, teething or illness", "Overtiredness or too much daytime sleep", "Screens or stimulation before bed", "Separation anxiety or nightmares", "Snoring/mouth breathing may indicate a breathing or adenoid problem" ],
  home: [ "Fixed bedtime and a 20–30 minute calming routine.", "Dark, cool, quiet room; consistent sleeping place.", "No screens for 1 hour before bed.", "Respond calmly and consistently to night waking.", "Keep a sleep log in the app for the expert to review." ],
  avoid: [ "Giving sedatives or herbal sleep remedies unadvised", "Caffeinated or sugary drinks in the evening", "Changing routines nightly", "Shouting or threats at bedtime" ],
  doctor: [ "Loud snoring, pauses in breathing or gasping", "Sleepwalking or night terrors that are frequent or dangerous", "Severe daytime sleepiness or behaviour change", "Sleep trouble lasting weeks despite routines" ],
  emergency: [ "Breathing pauses with blue lips", "Seizure-like movements during sleep", "A baby who is hard to wake or unusually floppy" ]

health "Underweight concerns", 0, 144, "What underweight means and how to help.",
  what: "A child is considered underweight when weight is much lower than expected for their age and their own growth pattern. Look at the trend over time, not a single reading.",
  causes: [ "Not enough calories or protein", "Frequent infections or diarrhoea", "Feeding difficulties or poor latch", "Food allergy or intolerance", "Medical conditions such as anaemia, coeliac disease, thyroid or heart problems" ],
  home: [ "Track weight and height regularly in the Growth tracker.", "Offer 5–6 small nutrient-dense meals: ghee, eggs, paneer, nut/seed powders, banana, dal.", "Continue breastfeeding if applicable.", "Treat anaemia and infections promptly with medical advice.", "Share your child's growth chart and food log with the doctor or expert." ],
  avoid: [ "Weight gain supplements or powders without medical advice", "Force-feeding", "Replacing meals with milk or juice", "Comparing with other children" ],
  doctor: [ "Weight falling or stuck for more than 1–2 months", "Slow height growth or delayed milestones", "Frequent illness, tiredness, or swollen belly or feet", "Prolonged diarrhoea or poor feeding" ],
  emergency: [ "Severe wasting or swollen feet", "Not feeding, lethargy or repeated vomiting", "Signs of dehydration or breathing difficulty" ]

health "Excessive crying in babies and toddlers", 0, 36, "Colic, discomfort and everyday distress.",
  what: "Crying is how babies communicate. Colic — long, unexplained crying spells in a healthy baby — peaks around 6 weeks and usually eases by 4–5 months.",
  causes: [ "Hunger, wet nappy, gas, tiredness", "Overstimulation or too hot/cold", "Colic or reflux", "Illness, ear infection or pain", "In toddlers: frustration, hunger, tiredness or big feelings" ],
  home: [ "Run through the checklist: feed, burp, change, temperature, tiredness.", "Hold close, swaddle snugly, rock gently, use white noise.", "Skin-to-skin or a warm bath.", "Take turns with another adult; step away briefly if you feel overwhelmed." ],
  avoid: [ "Shaking a baby, ever", "Giving gripe water, sedatives or medicines without advice", "Letting a very young baby cry unchecked for long periods" ],
  doctor: [ "Crying more than usual for days", "Poor feeding, vomiting or fever", "Crying with a rash, swelling or when the baby is touched", "You feel exhausted or unable to cope — ask for help" ],
  emergency: [ "Inconsolable high-pitched crying with a bulging soft spot", "Crying with vomiting that is green or bloody", "Baby limp, pale, hard to wake or breathing with difficulty", "Crying after a fall or injury" ]
