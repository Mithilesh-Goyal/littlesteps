module ApplicationHelper
  ICONS = {
    home: '<path d="M3 11.5 12 4l9 7.5"/><path d="M5 10v10h5v-6h4v6h5V10"/>',
    compass: '<circle cx="12" cy="12" r="9"/><path d="m15.5 8.5-2 5-5 2 2-5z"/>',
    baby: '<circle cx="12" cy="12" r="9"/><path d="M9 10h.01M15 10h.01M9.5 15c1.5 1.3 3.5 1.3 5 0"/><path d="M12 3c-1 1-1 2 0 3"/>',
    chat: '<path d="M21 12a8 8 0 0 1-11.6 7.1L4 20l1-4.6A8 8 0 1 1 21 12z"/>',
    user: '<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 3.6-7 8-7s8 3 8 7"/>',
    bell: '<path d="M6 9a6 6 0 1 1 12 0c0 6 2 7 2 7H4s2-1 2-7z"/><path d="M10 20a2 2 0 0 0 4 0"/>',
    search: '<circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/>',
    plus: '<path d="M12 5v14M5 12h14"/>',
    send: '<path d="m22 2-11 11"/><path d="m22 2-7 20-4-9-9-4z"/>',
    clip: '<path d="m21 11-9 9a5 5 0 0 1-7-7l9-9a3.5 3.5 0 0 1 5 5l-9 9a2 2 0 0 1-3-3l8-8"/>',
    mic: '<rect x="9" y="3" width="6" height="12" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/>',
    check: '<path d="m5 12 5 5 9-10"/>',
    bookmark: '<path d="M6 3h12v18l-6-4-6 4z"/>',
    share: '<circle cx="6" cy="12" r="2.5"/><circle cx="18" cy="6" r="2.5"/><circle cx="18" cy="18" r="2.5"/><path d="m8.2 11 7.6-4M8.2 13l7.6 4"/>',
    globe: '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3 3 15 0 18M12 3c-3 3-3 15 0 18"/>',
    shield: '<path d="M12 3 4 6v6c0 5 3.5 8 8 9 4.5-1 8-4 8-9V6z"/><path d="m9 12 2 2 4-4"/>',
    clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
    x: '<path d="M6 6l12 12M18 6 6 18"/>',
    chevron: '<path d="m9 6 6 6-6 6"/>',
    back: '<path d="m15 6-6 6 6 6"/>',
    menu: '<path d="M4 7h16M4 12h16M4 17h16"/>',
    grid: '<rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/>',
    wallet: '<rect x="3" y="6" width="18" height="14" rx="3"/><path d="M3 10h18M16 15h2"/>',
    book: '<path d="M4 5a2 2 0 0 1 2-2h13v16H6a2 2 0 0 0-2 2z"/><path d="M4 19V5"/>',
    chart: '<path d="M4 20V4M4 20h16"/><path d="m7 15 4-5 3 3 5-7"/>',
    star: '<path d="m12 3 2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1L3.2 9.5l6.1-.9z"/>',
    gift: '<rect x="3" y="8" width="18" height="4"/><path d="M5 12v9h14v-9M12 8v13M12 8c-3 0-5-4-2-4 2 0 2 4 2 4zm0 0c3 0 5-4 2-4-2 0-2 4-2 4z"/>',
    alert: '<path d="M12 3 2 21h20z"/><path d="M12 10v5M12 18h.01"/>',
    download: '<path d="M12 4v12m-5-5 5 5 5-5M5 20h14"/>',
    trash: '<path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13"/>',
    edit: '<path d="M4 20h4L19 9l-4-4L4 16z"/>',
    logout: '<path d="M9 4H5v16h4M16 8l4 4-4 4M20 12H9"/>',
    video: '<rect x="3" y="6" width="13" height="12" rx="2"/><path d="m16 10 5-3v10l-5-3"/>',
    phone: '<rect x="7" y="2" width="10" height="20" rx="2"/><path d="M11 18h2"/>',
    calendar: '<rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 10h18M8 3v4M16 3v4"/>',
    users: '<circle cx="9" cy="8" r="3.5"/><path d="M2 20c0-3.5 3-6 7-6s7 2.5 7 6"/><path d="M16 4.5a3.5 3.5 0 0 1 0 7M22 20c0-2.5-1.8-4.5-4.5-5.5"/>',
    settings: '<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M19 5l-2 2M7 17l-2 2"/>'
  }.freeze

  def icon(name, size: 22, cls: nil)
    body = ICONS.fetch(name.to_sym) { ICONS[:grid] }
    tag.svg(body.html_safe, class: [ "ic", cls ].compact.join(" "), width: size, height: size, viewBox: "0 0 24 24",
            fill: "none", stroke: "currentColor", "stroke-width": 1.8, "stroke-linecap": "round", "stroke-linejoin": "round", "aria-hidden": "true")
  end

  def rupees(paise)
    r = paise.to_i / 100.0
    number_to_currency(r, unit: "₹", precision: (r == r.to_i ? 0 : 2), delimiter: ",")
  end

  # Markdown with raw HTML stripped and safe links only.
  def render_body(text)
    @md ||= Redcarpet::Markdown.new(Redcarpet::Render::HTML.new(filter_html: true, safe_links_only: true, hard_wrap: true, link_attributes: { rel: "noopener nofollow", target: "_blank" }),
                                    autolink: true, lists_without_blank_lines: true, no_intra_emphasis: true)
    sanitize(@md.render(text.to_s), tags: %w[h2 h3 h4 p ul ol li strong em a br blockquote table thead tbody tr th td hr], attributes: %w[href rel target])
  end

  def setting(key) = Setting.get(key)

  def clock_time(t) = t&.strftime("%I:%M %p")&.sub(/\A0/, "")
  def short_date(t) = t&.strftime("%d %b %Y")
  def day_label(t)
    return "Today" if t.to_date == Date.current
    return "Yesterday" if t.to_date == Date.current - 1
    t.strftime("%d %b %Y")
  end

  def nav_link(label, path, icon_name, match: nil, badge: 0)
    active = match ? request.path.match?(match) : current_page?(path)
    link_to path, class: [ "nav-item", ("is-active" if active) ].compact.join(" "), "aria-current": (active ? "page" : nil) do
      safe_join([ icon(icon_name), tag.span(label), (tag.span(badge, class: "nav-badge") if badge.to_i.positive?) ].compact)
    end
  end

  def status_pill(text, tone = nil)
    tone ||= case text.to_s.downcase
    when "paid", "active", "published", "confirmed", "approved", "given", "yes" then "ok"
    when "failed", "refunded", "blocked", "hidden", "overdue", "cancelled" then "bad"
    when "created", "pending", "requested", "draft", "upcoming" then "warn"
    else "muted"
    end
    tag.span(text.to_s.humanize, class: "pill pill-#{tone}")
  end

  def child_avatar(child, size: 56)
    if child.photo.attached?
      image_tag child.photo, class: "avatar", style: "width:#{size}px;height:#{size}px", alt: child.name
    else
      tag.span(child.avatar_emoji, class: "avatar avatar-emoji", style: "width:#{size}px;height:#{size}px;font-size:#{size * 0.55}px")
    end
  end

  # Server-rendered SVG line chart; no JS library needed.
  def line_chart(points, unit:, color: "var(--mint-600)")
    return content_tag(:p, "Add at least two measurements to see the trend.", class: "muted small") if points.size < 2
    w, h, pad = 320.0, 150.0, 26.0
    xs = points.map { |p| p[0].to_time.to_f }
    ys = points.map { |p| p[1].to_f }
    xmin, xmax = xs.min, xs.max
    ymin = ys.min - (ys.max - ys.min).abs * 0.15 - 0.2
    ymax = ys.max + (ys.max - ys.min).abs * 0.15 + 0.2
    sx = ->(x) { pad + (x - xmin) / [ xmax - xmin, 1 ].max * (w - pad * 1.6) }
    sy = ->(y) { h - pad - (y - ymin) / [ ymax - ymin, 0.01 ].max * (h - pad * 1.6) }
    coords = points.map { |d, v| [ sx.call(d.to_time.to_f), sy.call(v.to_f) ] }
    path = coords.map { |x, y| "#{x.round(1)},#{y.round(1)}" }.join(" ")
    grid = 3.times.map { |i| y = pad / 2 + i * ((h - pad * 1.6) / 2); %(<line x1="#{pad}" x2="#{w - 6}" y1="#{y.round(1)}" y2="#{y.round(1)}" class="grid"/>) }.join
    dots = coords.each_with_index.map { |(x, y), i| %(<circle cx="#{x.round(1)}" cy="#{y.round(1)}" r="4" fill="#{color}"><title>#{points[i][0].strftime('%d %b %Y')}: #{points[i][1]} #{unit}</title></circle>) }.join
    first = points.first[0].strftime("%b %y")
    last = points.last[0].strftime("%b %y")
    raw(%(<svg viewBox="0 0 #{w.to_i} #{h.to_i}" class="chart" role="img" aria-label="Chart of #{unit} over time">#{grid}<polyline points="#{path}" fill="none" stroke="#{color}" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/>#{dots}<text x="#{pad}" y="#{h - 6}" class="axis">#{first}</text><text x="#{w - 6}" y="#{h - 6}" class="axis" text-anchor="end">#{last}</text><text x="#{pad}" y="12" class="axis">#{ymax.round(1)} #{unit}</text></svg>))
  end

  def bar_chart(series, key, prefix: "")
    max = [ series.map { |s| s[key].to_f }.max, 1 ].max
    content_tag(:div, class: "bars") do
      safe_join(series.map do |s|
        pct = (s[key].to_f / max * 100).round
        content_tag(:div, class: "bar-col", title: "#{s[:label]}: #{prefix}#{s[key]}") do
          content_tag(:span, "#{prefix}#{s[key]}", class: "bar-val") + content_tag(:div, "", class: "bar", style: "height:#{[ pct, 3 ].max}%") + content_tag(:span, s[:label], class: "bar-lbl")
        end
      end)
    end
  end
end
