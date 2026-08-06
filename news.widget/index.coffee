# news.widget
#
# Tabbed Google News headlines — Local / US / World. Data comes from the Google
# News RSS feeds (news.widget/lib/news.sh), refreshed hourly. Tabs switch instantly
# from the already-fetched data (no re-fetch on click).

command: "news.widget/lib/news.sh"

# Enable or disable this widget.
widgetEnabled: true   # true | false

# How often to re-fetch the news feeds. Übersicht expects milliseconds, so this is
# written as <minutes> * 60 * 1000, so edit the leading number to set the minutes.
refreshFrequency: 60 * 60 * 1000   # 60 minutes

# Default tab shown; also persists the user's current selection between refreshes.
activeTab: 'local'

# Max headlines shown per tab.
maxItems: 7

# Seconds to stay on each tab before auto-advancing to the next.
cycleSeconds: 30

# Drop obvious non-news that can leak into the city search results (Local tab).
NOISE_SOURCE: /realtor|zillow|apartments\.com|homes\.com|legacy\.com|obituar/i
NOISE_TITLE:  /\bobituary\b|\bfor sale\b|\bfor rent\b/i

tabs: [
  { key: 'local',         label: 'Local' }
  { key: 'top',           label: 'Top' }
  { key: 'us',            label: 'US' }
  { key: 'world',         label: 'World' }
  { key: 'business',      label: 'Business' }
  { key: 'tech',          label: 'Technology' }
  { key: 'entertainment', label: 'Entertainment' }
  { key: 'sports',        label: 'Sports' }
  { key: 'science',       label: 'Science' }
  { key: 'health',        label: 'Health' }
]

style: """
  // grid: col 2 · rows 3–7 · 1×5 — below the weather widget (see LAYOUT.md)
  top 190px
  left 340px

  color var(--text, #fff)
  text-shadow: 0 1px 1px rgba(20, 1, 1, 0.2)
  font-family -apple-system, BlinkMacSystemFont, system-ui, sans-serif   // macOS system font (San Francisco)

  .panel
    background var(--panel-bg, rgba(#000, .15))
    -webkit-backdrop-filter: blur(var(--panel-blur, 48px))
    backdrop-filter: blur(var(--panel-blur, 48px))
    border-radius 10px
    box-sizing border-box
    position relative        // anchor the countdown ring (top-right)
    display flex
    flex-direction column
    // Sized from the grid tokens the layout-controller publishes, with the old
    // literals as fallbacks so this widget still works standalone. The height calc
    // spells out what 440px meant: 5 rows tall, 5·UNIT + 4·GAP (see LAYOUT.md).
    width var(--grid-col, 320px)
    height calc(var(--grid-unit, 80px) * 5 + var(--grid-gap, 10px) * 4)
    overflow hidden
    padding 9px 10px 10px

  .widget-title
    font-size 10px
    text-transform uppercase
    font-weight bold
    margin-bottom 8px

  // Countdown ring (top-right): an arc that fills clockwise over the dwell time;
  // when it completes, the tab transitions. Kept understated (track = the base-bar
  // neutral, fill = the inactive tab colour) so it's there without drawing the eye.
  .news-ring
    position absolute
    top 9px
    right 10px
    width 13px
    height 13px
    transform rotate(-90deg)   // start the arc at 12 o'clock
    overflow visible

  .news-ring circle
    fill none
    stroke-width 5

  .news-ring-track
    stroke var(--level-base, rgba(#fff, .2))   // matches the now-playing base bar

  .news-ring-fill
    stroke rgba(127, 127, 137, .22)   // matches the inactive tab
    stroke-linecap round
    stroke-dasharray 56.549       // 2π·9
    stroke-dashoffset 56.549      // start empty

  @keyframes news-ring-fill
    0%
      stroke-dashoffset 56.549
    100%
      stroke-dashoffset 0

  // Tabs are a horizontal carousel: full labels in a row you swipe/scroll through,
  // faded at both ends to hint there's more. The active tab auto-scrolls into view.
  .news-tabs
    display flex
    gap 13px
    padding 2px 0 3px                 // vertical room for the pill shadow (overflow-y hidden would clip it)
    margin-bottom 5px
    overflow-x auto
    overflow-y hidden
    scrollbar-width none              // hide scrollbar (Firefox)
    // edge fades are applied dynamically (see updateFade): a side only fades when
    // there's actually more to scroll that way, so the ends are never dimmed.

  .news-tabs::-webkit-scrollbar
    display none

  .news-tab
    flex none                         // each tab keeps its full width; the strip scrolls
    white-space nowrap
    font-size 9px
    text-transform uppercase
    font-weight bold
    letter-spacing .3px
    color var(--text-secondary, rgba(#fff, .5))
    background rgba(127, 127, 137, .22)
    border-radius 7px
    padding 3px 9px
    cursor pointer
    box-shadow 0 1px 1px rgba(20, 1, 1, .10)   // standard shadow (matches the text-shadow)
    transition color .18s ease, background .18s ease

  // Hover highlights a tab.
  .news-tab:hover
    color var(--text, #fff)
    background rgba(127, 127, 137, .45)

  // Active tab: filled with the theme's primary accent.
  .news-tab.active
    color var(--text, #fff)
    background var(--primary, #FF2D55)

  // The list is a viewport; each tab's headlines live in a .news-page that slides
  // in/out horizontally (like the tab carousel) when the tab changes.
  .news-list
    position relative
    flex 1                       // fill remaining panel height
    overflow hidden              // clip the pages sliding in and out

  .news-page
    position absolute
    top 0
    left 0
    right 0
    bottom 0
    display flex
    flex-direction column
    justify-content space-between  // spread items top-to-bottom
    gap 9px                      // minimum gap; space-between adds more
    will-change transform

  .news-item
    display flex
    align-items flex-start
    gap 9px
    cursor pointer

  // Small pink square marking each headline (theme pink; matches the hover colour).
  .news-bullet
    flex-shrink 0
    width 6px
    height 6px
    margin-top 5px
    background var(--primary, #FF2D55)
    box-shadow 0 1px 1px rgba(20, 1, 1, 0.10)   // matches the widget shadow set

  .news-content
    flex 1
    min-width 0   // lets the title clamp / meta ellipsis inside the flex row

  .news-title
    font-size 13px
    font-weight 500
    line-height 1.25
    overflow hidden
    display -webkit-box
    -webkit-line-clamp 2
    -webkit-box-orient vertical
    transition color .15s ease

  // Hover highlights the headline in the theme's pink (--pink, set per scheme;
  // falls back to the iOS system pink when running standalone).
  .news-item:hover .news-title
    color var(--primary, #FF2D55)

  .news-meta
    font-size 9px
    font-weight 300
    color var(--text-secondary, rgba(#fff, .5))
    margin-top 2px
    overflow hidden
    white-space nowrap
    text-overflow ellipsis

  .news-empty
    font-size 11px
    font-weight 300
    color var(--text-secondary, rgba(#fff, .5))
"""

render: -> """
  <div class="panel">
    <div class="widget-title">News</div>
    <svg class="news-ring" viewBox="0 0 24 24">
      <circle class="news-ring-track" cx="12" cy="12" r="9"></circle>
      <circle class="news-ring-fill" cx="12" cy="12" r="9"></circle>
    </svg>
    <div class="news-tabs">
      #{("<div class='news-tab' data-tab='#{t.key}'>#{t.label}</div>" for t in @tabs).join('')}
    </div>
    <div class="news-list"></div>
  </div>
"""

# Decode XML/HTML entities (&#39; &amp; …) safely via a detached textarea.
decode: (s) ->
  return '' unless s
  el = document.createElement('textarea')
  el.innerHTML = s
  el.value

# Compact relative age from an RSS pubDate ("Wed, 23 Jul 2026 16:00:21 GMT").
relTime: (pubDate) ->
  return '' unless pubDate
  t = Date.parse(pubDate)
  return '' if isNaN(t)
  mins = Math.round((Date.now() - t) / 60000)
  return 'now'      if mins < 1
  return "#{mins}m" if mins < 60
  hrs = Math.round(mins / 60)
  return "#{hrs}h"  if hrs < 24
  "#{Math.round(hrs / 24)}d"

# (Re)start the countdown ring for the current tab. The ring fills over the dwell
# time (cycleSeconds); its `animationend` (bound in update) advances to the next
# tab — so the ring and the transition are always in sync. Restarting on every
# renderActive means a manual tab click resets the countdown. While paused (pointer
# hover) the animation is frozen, so the ring — and the transition — waits.
startRing: (domEl) ->
  ring = $(domEl).find('.news-ring-fill')[0]
  return unless ring
  dur = @cycleSeconds ? 60
  ring.style.animation = 'none'
  ring.getBoundingClientRect()   # force reflow so the restart takes effect
  ring.style.animation = "news-ring-fill #{dur}s linear"
  ring.style.animationPlayState = if @paused then 'paused' else 'running'

# Open an article in the default browser. Übersicht's WKWebView doesn't route
# target="_blank" out, and classic widgets don't get a `run` global — but the
# `uebersicht` run() just POSTs to the local /run/ endpoint, which executes a
# shell command for same-origin requests. A widget fetch is same-origin, so it
# carries the Origin/Referer the endpoint requires.
openUrl: (url) ->
  return unless url
  safe = url.replace /'/g, "'\\''"   # escape single quotes for the shell
  fetch '/run/', method: 'POST', body: "open '#{safe}'"

# Build the active tab's headlines into a fresh .news-page element (to slide in).
buildPage: ->
  self = this
  items = @data?[@activeTab] ? []
  $page = $('<div class="news-page"></div>')
  if items.length is 0
    $page.append $('<div class="news-empty">No headlines.</div>')
    return $page
  for it in items
    meta = [it.source, @relTime(it.pubDate)].filter((x) -> x and x.length).join(' · ')
    $item = $('<div class="news-item"><span class="news-bullet"></span><div class="news-content"><div class="news-title"></div><div class="news-meta"></div></div></div>')
    $item.find('.news-title').text it.title
    $item.find('.news-meta').text meta
    do (url = it.link) ->
      $item.on 'click', -> self.openUrl(url)
    $page.append $item
  $page

# One-time setup for the edge fades. The fade widths are registered as animatable
# <length> custom properties, so transitioning them eases the fade in/out instead
# of popping (a plain mask-image can't be transitioned; a typed custom prop can).
initFade: (el) ->
  return if not el or el._fadeInit
  el._fadeInit = true
  try
    CSS.registerProperty(name: '--news-fade-l', syntax: '<length>', inherits: false, initialValue: '0px')
    CSS.registerProperty(name: '--news-fade-r', syntax: '<length>', inherits: false, initialValue: '0px')
  catch e
    # already registered from an earlier load — that's fine, it's document-global
  m = "linear-gradient(to right, transparent 0, #000 var(--news-fade-l), #000 calc(100% - var(--news-fade-r)), transparent 100%)"
  el.style.webkitMaskImage = m
  el.style.maskImage = m
  el.style.transition = "--news-fade-l .3s ease, --news-fade-r .3s ease"

# Show the edge fade only where there's more to scroll: no left fade at the very
# start (so the first tab is never dimmed), no right fade at the very end.
updateFade: (el) ->
  return unless el
  @initFade(el)
  atStart = el.scrollLeft <= 1
  atEnd   = el.scrollLeft >= el.scrollWidth - el.clientWidth - 1
  el.style.setProperty('--news-fade-l', if atStart then '0px' else '18px')
  el.style.setProperty('--news-fade-r', if atEnd   then '0px' else '18px')

# Switch to the active tab as one coordinated motion: the pill highlight, the tab
# carousel, and the headlines all move together. The headlines slide horizontally
# (like the tabs) — the outgoing page slides one way as the new page slides in from
# the other side — with the direction following which way you moved through the tabs.
renderActive: (domEl) ->
  div = $(domEl)
  $list = div.find('.news-list')

  # Restart the countdown ring for this tab (fills over the dwell, then transitions).
  @startRing(domEl)

  # Highlight the active pill and scroll it into view (in step with the slide).
  div.find('.news-tab').each (i, el) =>
    $(el).toggleClass 'active', $(el).attr('data-tab') is @activeTab
  tabsEl = div.find('.news-tabs')[0]
  activeEl = div.find('.news-tab.active')[0]
  if tabsEl and activeEl and tabsEl.scrollTo
    pad = 18
    if @activeTab is @tabs[0].key
      tabsEl.scrollTo(left: 0, behavior: 'smooth')
    else if @activeTab is @tabs[@tabs.length - 1].key
      tabsEl.scrollTo(left: tabsEl.scrollWidth, behavior: 'smooth')
    else
      left  = activeEl.offsetLeft
      right = left + activeEl.offsetWidth
      if left < tabsEl.scrollLeft + pad
        tabsEl.scrollTo(left: Math.max(0, left - pad), behavior: 'smooth')
      else if right > tabsEl.scrollLeft + tabsEl.clientWidth - pad
        tabsEl.scrollTo(left: right - tabsEl.clientWidth + pad, behavior: 'smooth')
    @updateFade(tabsEl)

  # Slide direction: +1 = the new page enters from the right (moving forward through
  # the tabs), -1 = from the left (moving back, e.g. the wrap from last tab to first).
  keys = (t.key for t in @tabs)
  newIdx = keys.indexOf(@activeTab)
  oldIdx = if @renderedTab? then keys.indexOf(@renderedTab) else newIdx
  dir = if newIdx >= oldIdx then 1 else -1
  @renderedTab = @activeTab

  clearTimeout(@_slideTimer) if @_slideTimer
  $new = @buildPage()

  # Drop any stale pages left over from an interrupted slide; keep the front one.
  $pages = $list.children('.news-page')
  $old = $pages.last()
  $pages.not($old).remove()

  if $old.length is 0
    # First paint: nothing to slide from, just place the page.
    $new.css transform: 'translateX(0)'
    $list.append $new
    return

  # Park the new page just offscreen, force a reflow so that start position sticks,
  # then slide the old page out and the new page in together.
  $new.css transform: "translateX(#{dir * 100}%)", transition: 'none'
  $list.append $new
  $list[0].offsetWidth
  $old.css transition: 'transform .35s ease'
  $new.css transition: 'transform .35s ease'
  $old.css transform: "translateX(#{-dir * 100}%)"
  $new.css transform: 'translateX(0)'
  @_slideTimer = setTimeout (-> $old.remove()), 400

update: (output, domEl) ->
  # Hide entirely when disabled.
  if not @widgetEnabled
    $(domEl).css('display', 'none')
    return
  $(domEl).css('display', '')
  max = @maxItems ? 7
  @data = {}
  @data[t.key] = [] for t in @tabs
  for line in (output or '').split('\n')
    parts = line.split('\t')
    continue unless parts.length >= 2
    [key, rawTitle, source, pubDate, link] = parts
    continue unless @data[key]?
    continue if @data[key].length >= max
    title = @decode(rawTitle)
    source = @decode(source)
    continue if @NOISE_SOURCE.test(source) or @NOISE_TITLE.test(title)
    # Google appends " - Source" to the title; drop it since we show source separately.
    title = title.slice(0, -(source.length + 3)) if source and title.endsWith(" - #{source}")
    @data[key].push { title: title, source: source, pubDate: pubDate, link: @decode(link) }

  @activeTab ?= 'local'

  # (Re)bind tab clicks — switch instantly from stored data, no re-fetch.
  self = this
  $(domEl).find('.news-tab').off('click.news').on 'click.news', ->
    self.activeTab = $(this).attr('data-tab')
    self.renderActive(domEl)   # renderActive restarts the ring, resetting the countdown

  # Swipe/scroll the tab carousel horizontally (trackpad left/right, or mouse wheel).
  $(domEl).find('.news-tabs').off('wheel.news').on 'wheel.news', (e) ->
    o = e.originalEvent
    d = if Math.abs(o.deltaX) >= Math.abs(o.deltaY) then o.deltaX else o.deltaY
    return unless d
    this.scrollLeft += d
    e.preventDefault()

  # Re-evaluate the edge fades on every scroll (manual swipe or programmatic slide).
  $(domEl).find('.news-tabs').off('scroll.news').on 'scroll.news', ->
    self.updateFade(this)

  # Advance to the next tab when the countdown ring completes (fills to 12 o'clock),
  # then renderActive restarts the ring for the new tab. Bound once.
  unless @_ringBound
    ringEl = $(domEl).find('.news-ring-fill')[0]
    if ringEl
      @_ringBound = true
      ringEl.addEventListener 'animationend', =>
        keys = (t.key for t in @tabs)
        i = keys.indexOf(@activeTab)
        @activeTab = keys[(i + 1) % keys.length]
        @renderActive(domEl)

  # Freeze the countdown while the pointer is over the widget, so headlines don't
  # slide away mid-read; it resumes from where it left off once the pointer leaves.
  # Bound once (native mouseenter/leave don't bubble, so they won't stack).
  unless @_hoverBound
    panelEl = $(domEl).find('.panel')[0]
    if panelEl
      @_hoverBound = true
      setRing = (state) => $(domEl).find('.news-ring-fill').css('animation-play-state', state)
      panelEl.addEventListener 'mouseenter', =>
        @paused = true
        setRing('paused')
      panelEl.addEventListener 'mouseleave', =>
        @paused = false
        setRing('running')

  @renderActive(domEl)
