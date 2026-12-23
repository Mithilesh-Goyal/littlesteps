class Article < ApplicationRecord
  include Localizable
  include AgeRanged

  KINDS = %w[article video infographic pdf course food_chart health_guide].freeze
  KIND_LABELS = { "article" => "Article", "video" => "Video", "infographic" => "Infographic", "pdf" => "PDF guide",
                  "course" => "Course", "food_chart" => "Food chart", "health_guide" => "Health guide" }.freeze

  belongs_to :category, optional: true
  has_many :bookmarks, dependent: :destroy
  has_one_attached :cover
  has_one_attached :file
  localizes :title, :summary, :body

  before_validation :set_slug
  before_save :stamp_published_at

  validates :title_en, presence: true, length: { maximum: 200 }
  validates :kind, inclusion: { in: KINDS }
  validates :slug, presence: true, uniqueness: true
  validates :video_url, format: { with: %r{\Ahttps?://\S+\z}i, message: "must start with http:// or https://" }, allow_blank: true
  validate :uploads_are_safe

  scope :published, -> { where(published: true) }
  scope :newest, -> { order(Arel.sql("COALESCE(published_at, created_at) DESC")) }
  scope :trending, -> { published.order(views_count: :desc) }
  scope :search, ->(q) {
    t = "%#{sanitize_sql_like(q.to_s.strip)}%"
    where("title_en ILIKE :t OR title_hi ILIKE :t OR summary_en ILIKE :t OR body_en ILIKE :t", t: t)
  }

  def to_param = slug
  def kind_label = KIND_LABELS[kind]

  def video_embed_url
    return nil if video_url.blank?
    if (m = video_url.match(%r{(?:youtube\.com/watch\?v=|youtu\.be/|youtube\.com/embed/)([\w-]{11})}))
      "https://www.youtube-nocookie.com/embed/#{m[1]}"
    end
  end

  private

  IMAGE_TYPES = %w[image/png image/jpeg image/webp image/gif].freeze
  FILE_TYPES = %w[application/pdf image/png image/jpeg video/mp4].freeze

  def uploads_are_safe
    errors.add(:cover, "must be a PNG, JPG or WebP image") if cover.attached? && !IMAGE_TYPES.include?(cover.blob.content_type)
    errors.add(:cover, "must be under 5 MB") if cover.attached? && cover.blob.byte_size > 5.megabytes
    errors.add(:file, "must be a PDF, image or MP4") if file.attached? && !FILE_TYPES.include?(file.blob.content_type)
    errors.add(:file, "must be under 50 MB") if file.attached? && file.blob.byte_size > 50.megabytes
  end

  def set_slug
    return if slug.present?
    base = title_en.to_s.parameterize.presence || SecureRandom.hex(4)
    candidate = base
    n = 2
    while Article.where.not(id: id).exists?(slug: candidate)
      candidate = "#{base}-#{n}"
      n += 1
    end
    self.slug = candidate
  end

  def stamp_published_at
    self.published_at ||= Time.current if published?
  end
end
