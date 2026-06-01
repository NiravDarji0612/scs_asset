module ApplicationHelper
  include Pagy::Frontend

  def page_title(title = nil)
    base = "SCS Asset · EMS"
    title.present? ? "#{title} · #{base}" : base
  end

  def task_status_color(status)
    {
      backlog:     "badge-gray",
      todo:        "badge-blue",
      in_progress: "badge-amber",
      review:      "badge-violet",
      done:        "badge-green"
    }.fetch(status.to_sym, "badge-gray")
  end

  def task_status_dot(status)
    {
      backlog: "bg-surface-400", todo: "bg-sky-500", in_progress: "bg-amber-500",
      review: "bg-violet-500", done: "bg-emerald-500"
    }.fetch(status.to_sym, "bg-surface-400")
  end

  def priority_color(p)
    { low: "badge-gray", medium: "badge-blue", high: "badge-amber", urgent: "badge-red" }
      .fetch(p.to_sym, "badge-gray")
  end

  def priority_dot(p)
    { low: "bg-surface-400", medium: "bg-sky-500", high: "bg-amber-500", urgent: "bg-red-500" }
      .fetch(p.to_sym, "bg-surface-400")
  end

  def leave_status_color(s)
    { pending: "badge-amber", approved: "badge-green", rejected: "badge-red", cancelled: "badge-gray" }
      .fetch(s.to_sym, "badge-gray")
  end

  def avatar_color(name)
    palette = %w[bg-brand-100\ text-brand-700 bg-violet-100\ text-violet-700 bg-emerald-100\ text-emerald-700
                 bg-amber-100\ text-amber-700 bg-sky-100\ text-sky-700 bg-pink-100\ text-pink-700]
    palette[name.to_s.sum % palette.size]
  end

  def flash_class(level)
    {
      "notice"  => "bg-emerald-50 text-emerald-800 border-emerald-200",
      "alert"   => "bg-red-50 text-red-800 border-red-200",
      "error"   => "bg-red-50 text-red-800 border-red-200",
      "success" => "bg-emerald-50 text-emerald-800 border-emerald-200"
    }.fetch(level.to_s, "bg-sky-50 text-sky-800 border-sky-200")
  end

  # Tailwind-styled pagination using Pagy. Renders Prev/Next, numbered pages,
  # ellipsis gaps, active highlight, and a "Page X of Y" summary.
  def pagy_tailwind_nav(pagy)
    return "" if pagy.pages <= 1

    base_btn   = "inline-flex items-center justify-center min-w-9 h-9 px-3 rounded-md text-sm font-medium border transition focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-500 focus-visible:ring-offset-1"
    enabled    = "bg-white text-surface-700 border-surface-300 hover:bg-surface-100 hover:text-surface-900"
    disabled   = "bg-surface-50 text-surface-400 border-surface-200 cursor-not-allowed pointer-events-none"
    active     = "bg-brand-600 text-white border-brand-600 hover:bg-brand-700 hover:text-white shadow-soft"
    gap_cls    = "inline-flex items-center justify-center min-w-9 h-9 px-2 text-surface-400 select-none"

    prev_link =
      if pagy.prev
        link_to pagy_url_for(pagy, pagy.prev), class: "#{base_btn} #{enabled}", rel: "prev", aria: { label: "Previous page" } do
          safe_join([
            tag.svg(class: "h-4 w-4 mr-1", viewBox: "0 0 24 24", fill: "none", stroke: "currentColor", "stroke-width": "2", "stroke-linecap": "round", "stroke-linejoin": "round", "aria-hidden": "true") { tag.path(d: "M15 18l-6-6 6-6") },
            "Previous"
          ])
        end
      else
        tag.span class: "#{base_btn} #{disabled}", "aria-disabled": "true" do
          safe_join([
            tag.svg(class: "h-4 w-4 mr-1", viewBox: "0 0 24 24", fill: "none", stroke: "currentColor", "stroke-width": "2", "stroke-linecap": "round", "stroke-linejoin": "round", "aria-hidden": "true") { tag.path(d: "M15 18l-6-6 6-6") },
            "Previous"
          ])
        end
      end

    next_link =
      if pagy.next
        link_to pagy_url_for(pagy, pagy.next), class: "#{base_btn} #{enabled}", rel: "next", aria: { label: "Next page" } do
          safe_join([
            "Next",
            tag.svg(class: "h-4 w-4 ml-1", viewBox: "0 0 24 24", fill: "none", stroke: "currentColor", "stroke-width": "2", "stroke-linecap": "round", "stroke-linejoin": "round", "aria-hidden": "true") { tag.path(d: "M9 18l6-6-6-6") }
          ])
        end
      else
        tag.span class: "#{base_btn} #{disabled}", "aria-disabled": "true" do
          safe_join([
            "Next",
            tag.svg(class: "h-4 w-4 ml-1", viewBox: "0 0 24 24", fill: "none", stroke: "currentColor", "stroke-width": "2", "stroke-linecap": "round", "stroke-linejoin": "round", "aria-hidden": "true") { tag.path(d: "M9 18l6-6-6-6") }
          ])
        end
      end

    pages = pagy.series.map do |item|
      case item
      when Integer
        link_to item, pagy_url_for(pagy, item), class: "#{base_btn} #{enabled}", aria: { label: "Go to page #{item}" }
      when String # current page (string form of current number)
        tag.span item, class: "#{base_btn} #{active}", "aria-current": "page", "aria-label": "Page #{item}, current page"
      when :gap
        tag.span "…", class: gap_cls, "aria-hidden": "true"
      end
    end

    summary = tag.span "Page #{pagy.page} of #{pagy.pages}",
                       class: "text-xs text-surface-500 sm:ml-3 mt-2 sm:mt-0"

    tag.nav("aria-label": "Pagination", class: "flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 mt-4") do
      safe_join([
        tag.div(class: "flex flex-wrap items-center gap-1.5") do
          safe_join([prev_link, *pages, next_link])
        end,
        summary
      ])
    end
  end
end
