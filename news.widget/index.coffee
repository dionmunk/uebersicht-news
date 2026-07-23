# news.widget
#
# Tabbed Google News headlines — Local / US / World. Data comes from the Google
# News RSS feeds (news.widget/lib/news.sh), refreshed hourly. Tabs switch instantly
# from the already-fetched data (no re-fetch on click).

command: "news.widget/lib/news.sh"

refreshFrequency: 3600000   # 1 hour

# Default tab shown; also persists the user's current selection between refreshes.
activeTab: 'local'

# Max headlines shown per tab.
maxItems: 7

# Drop obvious non-news that can leak into the city search results (Local tab).
NOISE_SOURCE: /realtor|zillow|apartments\.com|homes\.com|legacy\.com|obituar/i
NOISE_TITLE:  /\bobituary\b|\bfor sale\b|\bfor rent\b/i

tabs: [
  { key: 'local', label: 'Local' }
  { key: 'us',    label: 'US' }
  { key: 'world', label: 'World' }
]

style: """
  // grid: col 3 · rows 3–7 · 1×5  (under the weather widget) (see LAYOUT.md)
  top 190px
  left 670px

  color var(--text, #fff)
  text-shadow: 0 1px 1px rgba(20, 1, 1, 0.10)
  font-family -apple-system, BlinkMacSystemFont, system-ui, sans-serif   // macOS system font (San Francisco)

  .panel
    background var(--panel-bg, rgba(#000, .15))
    -webkit-backdrop-filter: blur(var(--panel-blur, 48px))
    backdrop-filter: blur(var(--panel-blur, 48px))
    border-radius 10px
    box-sizing border-box
    display flex
    flex-direction column
    width 320px
    height 440px          // 5 panels tall: 5·80 + 4·10 (see LAYOUT.md)
    overflow hidden
    padding 9px 10px 10px

  .widget-title
    font-size 10px
    text-transform uppercase
    font-weight bold
    margin-bottom 8px

  .news-tabs
    display flex
    gap 12px
    margin-bottom 10px

  .news-tab
    font-size 10px
    text-transform uppercase
    font-weight bold
    letter-spacing .3px
    color var(--secondary, rgba(#fff, .5))
    cursor pointer
    transition color .2s ease

  .news-tab.active
    color var(--text, #fff)

  // Hover highlights the tab in the theme's pink (matches the headline hover).
  .news-tab:hover
    color var(--ios-pink, #FF2D55)

  .news-list
    display flex
    flex-direction column
    flex 1                       // fill remaining panel height
    justify-content space-between  // spread items top-to-bottom
    gap 9px                      // minimum gap; space-between adds more
    transition opacity .45s ease  // crossfade on tab switch

  .news-item
    display flex
    align-items flex-start
    gap 9px
    cursor pointer

  // Small pink square marking each headline (theme pink; matches the hover colour).
  .news-bullet
    flex-shrink 0
    width 5px
    height 5px
    margin-top 5px
    background var(--ios-pink, #FF2D55)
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

  // Hover highlights the headline in the theme's pink (iOS palette; falls back
  // to system pink under schemes that don't define one).
  .news-item:hover .news-title
    color var(--ios-pink, #FF2D55)

  .news-meta
    font-size 9px
    font-weight 300
    color var(--secondary, rgba(#fff, .5))
    margin-top 2px
    overflow hidden
    white-space nowrap
    text-overflow ellipsis

  .news-empty
    font-size 11px
    font-weight 300
    color var(--secondary, rgba(#fff, .5))
"""

render: -> """
  <div class="panel">
    <div class="widget-title">News</div>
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

# Auto-advance to the next tab on an interval; restarts whenever it's (re)called,
# so a manual tab click resets the countdown.
startCycle: (domEl) ->
  clearInterval(@cycleTimer) if @cycleTimer
  self = this
  @cycleTimer = setInterval((->
    keys = (t.key for t in self.tabs)
    i = keys.indexOf(self.activeTab)
    self.activeTab = keys[(i + 1) % keys.length]
    self.renderActive(domEl)
  ), 60000)   # 60s

# Open an article in the default browser. Übersicht's WKWebView doesn't route
# target="_blank" out, and classic widgets don't get a `run` global — but the
# `uebersicht` run() just POSTs to the local /run/ endpoint, which executes a
# shell command for same-origin requests. A widget fetch is same-origin, so it
# carries the Origin/Referer the endpoint requires.
openUrl: (url) ->
  return unless url
  safe = url.replace /'/g, "'\\''"   # escape single quotes for the shell
  fetch '/run/', method: 'POST', body: "open '#{safe}'"

# Build the active tab's headline rows into $list (no animation).
fillList: ($list) ->
  self = this
  items = @data?[@activeTab] ? []
  $list.empty()
  if items.length is 0
    $list.append $('<div class="news-empty">No headlines.</div>')
    return
  for it in items
    meta = [it.source, @relTime(it.pubDate)].filter((x) -> x and x.length).join(' · ')
    $item = $('<div class="news-item"><span class="news-bullet"></span><div class="news-content"><div class="news-title"></div><div class="news-meta"></div></div></div>')
    $item.find('.news-title').text it.title
    $item.find('.news-meta').text meta
    do (url = it.link) ->
      $item.on 'click', -> self.openUrl(url)
    $list.append $item

# Update the tab highlight and crossfade the list to the active tab: fade the
# current headlines out, swap in the new ones, fade back in (CSS opacity transition).
renderActive: (domEl) ->
  div = $(domEl)
  div.find('.news-tab').each (i, el) =>
    $(el).toggleClass 'active', $(el).attr('data-tab') is @activeTab
  $list = div.find('.news-list')
  clearTimeout(@_fadeTimer) if @_fadeTimer
  $list.css 'opacity', 0
  @_fadeTimer = setTimeout (=>
    @fillList($list)
    $list.css 'opacity', 1
  ), 450

update: (output, domEl) ->
  max = @maxItems ? 7
  @data = { local: [], us: [], world: [] }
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
    self.renderActive(domEl)
    self.startCycle(domEl)   # reset the 60s countdown on manual switch

  @renderActive(domEl)
  @startCycle(domEl)
