# News

[![Creative Commons](https://flat.badgen.net/badge/license/CC-BY-NC-4.0/orange)](https://creativecommons.org/licenses/by-nc/4.0/)

A tabbed news widget for [Übersicht](http://tracesof.net/uebersicht/). It shows **Local**, **US**, **World**, **Business**, **Technology**, **Entertainment**, **Sports**, **Science**, and **Health** headlines pulled from Google News RSS feeds (no API key required). The tabs auto-cycle on a timer, with a small countdown ring in the corner showing when the next one is due; hovering the widget pauses it so you can read. You can also swipe (or scroll) through the tab strip and click any tab, and the headlines slide across as tabs change. Clicking a headline opens the article in your default browser. Colors are theme-aware, with sensible built-in defaults, so the widget works on its own.

## Screenshot

![Screenshot](screenshot.png)

## Local news (Local tab)

The Local tab can use a news source you provide, or fall back to the city detected from your IP.

- **Recommended: a direct link.** On [news.google.com](https://news.google.com), open the local section it suggests for you, copy the page URL, and paste it into `news.widget/lib/news.sh`:

  ```bash
  LOCAL_URL="https://news.google.com/topics/…?hl=en-US&gl=US&ceid=US:en"
  ```

  A normal Google News page URL is fine; the script converts it to the RSS feed automatically. Any other RSS feed URL (for example your local paper's) works too.

- **Fallback: your city.** If `LOCAL_URL` is left blank, the Local tab searches Google News for your city, auto-detected from your public IP via [ipinfo.io](https://ipinfo.io) (the same approach many weather widgets use). To override a wrong guess, pin your city in the same file:

  ```bash
  CITY="Your City"
  ```

## Options

At the top of `index.coffee`:

```coffeescript
  # How often to re-fetch the feeds. Written as <minutes> * 60 * 1000, so edit
  # the leading number to set the interval in minutes.
  refreshFrequency: 60 * 60 * 1000   # 60 minutes

  # Default tab shown; also persists your selection across refreshes.
  activeTab: 'local'

  # Max headlines shown per tab.
  maxItems: 7

  # Seconds to stay on each tab before auto-advancing to the next.
  cycleSeconds: 30
```

The category tabs come from Google News topic ids in `lib/news.sh`. To add, remove, or reorder tabs, edit the `topics` list there and the matching `tabs` array in `index.coffee` (the keys must match).

## How headline links open

Übersicht's WebView doesn't route `target="_blank"` to the browser, and classic widgets have no `run` global. Instead, clicking a headline POSTs `open '<url>'` to Übersicht's local `/run/` endpoint (a same-origin request, which the endpoint allows), which opens the article in your default browser. This works out of the box in Übersicht with no extra configuration.

## Installation

- Download the [repository](https://github.com/dionmunk/uebersicht-news/archive/master.zip) and extract it.
- Place the `news.widget` folder in your Übersicht extension folder.
- Refresh Übersicht.

## Theming

This widget is theme-aware. Its colors come from CSS custom properties (text, panel tint, status and series colors) with sensible built-in fallbacks, so it looks right on its own. Install the [Theme Controller](https://github.com/dionmunk/uebersicht-theme-controller) widget and this one automatically follows its color scheme and light/dark mode, staying in sync with the rest of the collection.

## Layout

This widget is layout-aware. Its size comes from CSS custom properties published by the [Layout Controller](https://github.com/dionmunk/uebersicht-layout-controller) widget (column width, base row height, and gap), with its own fixed values as fallbacks, so it sizes correctly on its own. Install the Layout Controller and you can drag this widget anywhere on the desktop, snap it into a column, and have it stay where you put it across reloads and restarts.

## License

This work is licensed under a [Creative Commons Attribution-NonCommercial 4.0 International License](https://creativecommons.org/licenses/by-nc/4.0/).
