# Builds a 7-day plan (food, activity, parenting focus) and a general sleep guide for a child's age.
# Sleep ranges are the commonly cited paediatric guideline ranges (total per 24h, naps included).
class PlanBuilder
  SLEEP = [
    [ 0, 3, "14–17 hours", "Short sleep cycles; feed on demand; always place baby on the back to sleep." ],
    [ 4, 11, "12–16 hours", "2–3 naps a day; a calm repeatable bedtime routine helps (bath, feed, lullaby)." ],
    [ 12, 35, "11–14 hours", "1–2 naps; keep a consistent wake-up time; dim lights an hour before bed." ],
    [ 36, 71, "10–13 hours", "Many children drop the daytime nap by 4–5 years; keep screens off before bedtime." ],
    [ 72, 144, "9–12 hours", "Fixed bedtime and wake-up, even on weekends; no screens in the bedroom." ]
  ].freeze

  THEMES = [
    [ "Mon", "Sensory play", "Explore textures — soft cloth, water, sand or kitchen items." ],
    [ "Tue", "Language day", "Name things, sing rhymes and read together for 15 minutes." ],
    [ "Wed", "Movement", "Tummy time, crawling, walking or outdoor play, as suits the age." ],
    [ "Thu", "Creative corner", "Colours, crayons, clay or simple music-making." ],
    [ "Fri", "Social skills", "Play with another child or family; practise turn-taking and sharing." ],
    [ "Sat", "Family time", "Cook or tidy together; let the child 'help' with small tasks." ],
    [ "Sun", "Calm & connect", "Slow day: cuddles, story time and an early, relaxed bedtime." ]
  ].freeze

  def initialize(child)
    @child = child
    @month = child.age_months
  end

  def call
    { sleep: sleep_guide, solids_started: @month >= 6, days: THEMES.each_with_index.map { |t, i| day(t, i) } }
  end

  private

  def sleep_guide
    from, to, hours, tip = SLEEP.find { |f, t, *_| @month >= f && @month <= t } || SLEEP.last
    { hours: hours, tip: tip }
  end

  def day(theme, i)
    meals = {}
    if @month < 6
      meals["Feeds"] = "Breast milk (or the formula your doctor advised) on demand. No water, honey or solids before 6 months."
    else
      %w[breakfast lunch snack dinner].each do |m|
        pool = Recipe.published.where(meal: m).for_month(@month).order(:id).to_a
        meals[m.capitalize] = pool.any? ? pool[(i + m.length) % pool.size].title_en : "Age-appropriate #{m} — see the food chart"
      end
    end
    activities = DailyTip.active.where(kind: "activity").for_month(@month).order(:id).to_a
    act = activities.any? ? activities[(i * 2) % activities.size].text_en : theme[2]
    { day: theme[0], theme: theme[1], focus: theme[2], meals: meals, activity: act }
  end
end
