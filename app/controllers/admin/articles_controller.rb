class Admin::ArticlesController < Admin::ResourceController
  self.resource_class = Article
  self.title = "Articles, videos & guides"
  self.intro = "One place for articles, videos, infographics, PDF guides, courses, food charts and health guides. Mark as published to show it to parents."
  self.search_columns = %w[title_en title_hi]
  self.filter_param = :kind
  self.filter_values = Article::KINDS
  self.permitted = %i[category_id kind title_en title_hi summary_en summary_hi body_en body_hi video_url min_month max_month published featured cover file]
  self.columns = [
    [ "Title", ->(r) { r.title_en } ], [ "Type", ->(r) { r.kind_label } ], [ "Category", ->(r) { r.category&.name_en } ],
    [ "Ages", ->(r) { r.age_range_label } ], [ "Views", ->(r) { r.views_count } ], [ "Status", ->(r) { r.published? ? "Published" : "Draft" } ]
  ]
  self.fields = [
    { name: :kind, label: "Content type", as: :select, options: Article::KIND_LABELS.map { |k, v| [ v, k ] } },
    { name: :category_id, label: "Category", as: :select, options: -> { Category.ordered.map { |c| [ c.name_en, c.id ] } }, blank: true },
    { name: :title_en, label: "Title (English)" }, { name: :title_hi, label: "Title (Hindi)" },
    { name: :summary_en, label: "Summary (English)", as: :text, rows: 2 }, { name: :summary_hi, label: "Summary (Hindi)", as: :text, rows: 2 },
    { name: :body_en, label: "Body (English)", as: :text, rows: 14, hint: "Use '## Heading', '- bullet' lines and blank lines between paragraphs (Markdown)." },
    { name: :body_hi, label: "Body (Hindi)", as: :text, rows: 10 },
    { name: :video_url, label: "Video link (YouTube or file URL)", hint: "For video content." },
    { name: :min_month, label: "Suitable from (months)", as: :number }, { name: :max_month, label: "Suitable until (months)", as: :number },
    { name: :cover, label: "Cover image (PNG/JPG/WebP, ≤ 5 MB)", as: :file }, { name: :file, label: "Downloadable file (PDF/image/MP4, ≤ 50 MB)", as: :file },
    { name: :featured, label: "Feature on home", as: :check }, { name: :published, label: "Published", as: :check }
  ]
  def defaults = { published: false, min_month: 0, max_month: 144, kind: params[:kind].presence_in(Article::KINDS) || "article" }
  def after_save(a)
    User.parents.where(active: true).find_each { |u| Notification.deliver(u, title: "New: #{a.title_en}", body: a.summary_en.to_s.truncate(100), kind: "article", url: "/articles/#{a.slug}", push: false) } if a.saved_change_to_published_at? && a.published?
  end
end
