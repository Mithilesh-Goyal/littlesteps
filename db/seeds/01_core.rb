# ---- Categories ----
category "newborn-care", "baby_care", "Newborn care", "नवजात की देखभाल", "👶", 1
category "feeding-basics", "baby_care", "Feeding basics", "स्तनपान और फ़ॉर्मूला", "🍼", 2
category "daily-care", "baby_care", "Daily baby care", "रोज़ की देखभाल", "🛁", 3
category "teething-vaccines", "baby_care", "Teething & vaccines", "दाँत और टीके", "💉", 4
category "food-charts", "food", "Age-wise food charts", "उम्र के अनुसार फ़ूड चार्ट", "🥗", 1
category "baby-food-recipes", "food", "Recipes & meal ideas", "रेसिपी और भोजन विचार", "🥣", 2
category "key-nutrients", "food", "Iron, calcium & protein", "आयरन, कैल्शियम, प्रोटीन", "🥛", 3
category "food-safety", "food", "Food safety & feeding problems", "भोजन सुरक्षा", "⚠️", 4
category "common-illnesses", "health", "Common child health problems", "बच्चों की आम बीमारियाँ", "🌡️", 1
category "emotions-behaviour", "behaviour", "Emotions & tantrums", "भावनाएँ और ज़िद", "😤", 1
category "habits-discipline", "behaviour", "Habits & discipline", "आदतें और अनुशासन", "🌟", 2
category "growth-milestones", "growth", "Growth & milestones", "विकास के पड़ाव", "📏", 1
category "brain-learning", "growth", "Brain, speech & learning", "दिमाग, भाषा और सीखना", "🧠", 2
category "positive-parenting", "parenting", "Positive parenting", "सकारात्मक पालन-पोषण", "💞", 1
category "school-and-learning", "parenting", "School, study & screens", "स्कूल, पढ़ाई और स्क्रीन", "🎒", 2
category "special-needs", "special", "Premature, twins & special needs", "समय-पूर्व, जुड़वाँ, विशेष ज़रूरतें", "🌈", 1
category "developmental-delay", "special", "Delays, autism & ADHD awareness", "विकास में देरी जागरूकता", "🧩", 2
category "family-situations", "special", "Working & single parenting", "कामकाजी और सिंगल पेरेंटिंग", "🏡", 3

# ---- Packages (sample prices — editable in Admin → Packages) ----
[
  [ "Basic Consultation", "One focused question round with the expert.", 9900, 3, "3 days of private chat\nShare photos & reports\nOne child's concern", false, 1 ],
  [ "Standard Consultation", "Ideal for feeding, sleep or behaviour concerns.", 19900, 7, "7 days of private chat\nPhotos, reports & voice notes\nPersonalised guidance plan\nFollow-up within the week", true, 2 ],
  [ "Premium Consultation", "Deeper support with a written plan.", 49900, 15, "15 days of private chat\nDetailed diet & routine plan\nPriority replies\nGrowth & milestone review", false, 3 ],
  [ "Monthly Parenting Support", "Ongoing guidance as your child grows.", 99900, 30, "30 days of private chat\nWeekly check-ins\nFood, sleep & behaviour plans\nAppointment booking", false, 4 ]
].each do |n, d, price, days, feats, hl, pos|
  Package.find_or_initialize_by(name: n).tap { |p| p.update!(description: d, price_paise: price, validity_days: days, features: feats, highlighted: hl, position: pos, active: true) if p.new_record? }
end

# ---- Milestones (typical ages; not diagnostic) ----
[
  [ 2, "social", "Smiles at people", "लोगों को देखकर मुस्कुराता है" ], [ 2, "cognitive", "Follows a moving object with the eyes", nil ], [ 2, "speech", "Makes cooing sounds", nil ], [ 2, "motor", "Lifts head briefly during tummy time", nil ],
  [ 4, "social", "Laughs out loud", nil ], [ 4, "motor", "Holds head steady without support", nil ], [ 4, "motor", "Brings hands to mouth", nil ], [ 4, "speech", "Babbles and 'talks back'", nil ], [ 4, "cognitive", "Reaches for a toy", nil ],
  [ 6, "motor", "Rolls over both ways", "दोनों तरफ़ पलटता है" ], [ 6, "motor", "Sits with support", nil ], [ 6, "speech", "Responds to own name", nil ], [ 6, "social", "Recognises familiar faces", nil ], [ 6, "cognitive", "Passes an object from hand to hand", nil ],
  [ 9, "motor", "Sits without support", nil ], [ 9, "motor", "Crawls or scoots", "घुटनों के बल चलता है" ], [ 9, "motor", "Picks up small items with finger and thumb", nil ], [ 9, "social", "Plays peek-a-boo", nil ], [ 9, "speech", "Says 'mama' or 'dada' (not yet specific)", nil ],
  [ 12, "motor", "Pulls up to stand / cruises along furniture", nil ], [ 12, "speech", "Says 'mama' or 'dada' meaning the parent", nil ], [ 12, "social", "Waves bye-bye", nil ], [ 12, "cognitive", "Follows a simple instruction like 'give me'", nil ],
  [ 15, "motor", "Walks alone", "अकेले चलता है" ], [ 15, "speech", "Uses a few words", nil ], [ 15, "social", "Points to show you something", nil ], [ 15, "cognitive", "Scribbles with a crayon", nil ],
  [ 18, "motor", "Runs (stiffly) and climbs onto furniture", nil ], [ 18, "speech", "Says about 10 words", nil ], [ 18, "motor", "Feeds self with a spoon", nil ], [ 18, "social", "Pretend play, e.g. feeding a doll", nil ],
  [ 24, "motor", "Kicks a ball", nil ], [ 24, "speech", "Puts two words together", nil ], [ 24, "cognitive", "Follows two-step instructions", nil ], [ 24, "social", "Plays beside other children", nil ],
  [ 30, "motor", "Jumps with both feet", nil ], [ 30, "speech", "Says short 3-word sentences", nil ], [ 30, "social", "Shows affection and tries to help", nil ],
  [ 36, "motor", "Pedals a tricycle", nil ], [ 36, "speech", "Strangers can understand most speech", nil ], [ 36, "social", "Takes turns in games", nil ], [ 36, "cognitive", "Names colours and counts a few objects", nil ],
  [ 48, "motor", "Hops on one foot", nil ], [ 48, "cognitive", "Draws a person with 2–4 body parts", nil ], [ 48, "speech", "Tells simple stories", nil ],
  [ 60, "motor", "Skips and catches a bounced ball", nil ], [ 60, "cognitive", "Counts to 10 and knows some letters", nil ], [ 60, "social", "Plays cooperatively and follows rules", nil ]
].each { |age, area, en, hi| Milestone.find_or_create_by!(age_months: age, title_en: en) { |m| m.area = area; m.title_hi = hi } }

# ---- FAQs ----
[
  [ "Is LittleSteps a replacement for my doctor?", "No. We provide parenting education and guidance. We never diagnose, prescribe medicines or give doses. For illness, always see a qualified paediatrician, and use emergency services for urgent signs." ],
  [ "How does the paid consultation work?", "Choose a plan, pay with UPI or card via Razorpay, and your private chat opens instantly. Describe your concern, share photos or reports, and the expert replies in the chat. The plan is valid for the number of days shown." ],
  [ "How fast will the expert reply?", "Replies are best-effort during working hours, usually within a few hours. The chat is not an emergency service." ],
  [ "Are my child's details private?", "Yes. Only you and the expert can see your chat and your child's profile. Uploaded files are private and served through short-lived secure links. You can delete data at any time." ],
  [ "Can I add more than one child?", "Yes — add as many children as you like; each has their own growth, milestones, vaccinations and reminders." ],
  [ "What if my payment fails or money is deducted?", "If the payment didn't complete, any debited amount is returned by your bank/Razorpay automatically within 5–7 working days. Contact support with your payment ID if it doesn't." ],
  [ "Can I get a refund?", "Refunds are considered case by case by the expert team and go back to your original payment method." ],
  [ "Is the vaccination schedule official?", "It is a general reminder list following the commonly used India schedule. Your paediatrician's advice always takes priority." ],
  [ "Does the app work in Hindi?", "The app interface and key content support Hindi and English. Switch language anytime from the top bar." ]
].each_with_index { |(q, a), i| Faq.find_or_create_by!(question_en: q) { |f| f.answer_en = a; f.position = i } }

# ---- Quizzes ----
Quiz.find_or_create_by!(title_en: "Starting solids: true or false?") do |q|
  q.min_month = 4; q.max_month = 18
  q.questions = [
    { "q" => "At what age do most babies start complementary foods?", "options" => [ "2 months", "About 6 months", "9 months" ], "answer" => 1, "explain" => "Exclusive breast milk (or formula) is advised for about the first 6 months." },
    { "q" => "Is honey safe for a 9-month-old?", "options" => [ "Yes, a little", "No — avoid until after 12 months" ], "answer" => 1, "explain" => "Honey can carry spores that cause infant botulism." },
    { "q" => "How should you introduce new foods?", "options" => [ "Several at once", "One at a time, a few days apart" ], "answer" => 1, "explain" => "It helps you spot any allergy or intolerance." },
    { "q" => "Whole grapes and whole nuts for toddlers are…", "options" => [ "Fine", "Choking hazards" ], "answer" => 1, "explain" => "Cut grapes lengthwise and offer nuts only as powder or paste." }
  ]
end
Quiz.find_or_create_by!(title_en: "Calm parenting check-in") do |q|
  q.min_month = 12; q.max_month = 144
  q.questions = [
    { "q" => "Your toddler has a tantrum in a shop. What helps most first?", "options" => [ "Shout so they stop", "Stay calm, keep them safe, name the feeling", "Give in immediately" ], "answer" => 1, "explain" => "Calm presence helps the child's brain settle. Teach and talk once they've calmed." },
    { "q" => "Which is closest to 'discipline without punishment'?", "options" => [ "Clear limits with empathy and consistent follow-through", "No rules at all", "Taking away love" ], "answer" => 0, "explain" => "Discipline means teaching. Limits + warmth + consistency work better than fear." },
    { "q" => "WHO advice for screen time under 2 years is…", "options" => [ "1 hour a day", "Avoid sedentary screen time", "As much as they enjoy" ], "answer" => 1, "explain" => "Interactive play, talking and reading are best for brain development at this age." }
  ]
end
