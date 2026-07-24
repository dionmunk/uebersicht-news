# News

[![Creative Commons](https://flat.badgen.net/badge/license/CC-BY-NC-4.0/orange)](https://creativecommons.org/licenses/by-nc/4.0/)

A tabbed news widget for [Übersicht](http://tracesof.net/uebersicht/). It shows **Local**, **US**, and **World** headlines pulled from Google News RSS feeds (no API key required), refreshed hourly. Tabs auto-cycle, and clicking a headline opens the article in your default browser. Colors are theme-aware, with sensible built-in defaults, so the widget works on its own.

## Screenshot

![Screenshot](screenshot.png)

## Location (Local tab)

The Local tab searches Google News for your city, which is auto-detected from your public IP via [ipinfo.io](https://ipinfo.io) (the same approach many weather widgets use). If you'd rather not rely on IP detection, or it guesses wrong, pin your city in `news.widget/lib/news.sh`:

```bash
CITY="Your City"
```

## Options

At the top of `index.coffee`:

```coffeescript
  # Default tab shown ('local' | 'us' | 'world'); also persists across refreshes.
  activeTab: 'local'

  # Max headlines shown per tab.
  maxItems: 7
```

`lib/news.sh` holds the Google News topic ids for the US and World feeds if you want to swap them for different Google News topics.

## How headline links open

Übersicht's WebView doesn't route `target="_blank"` to the browser, and classic widgets have no `run` global. Instead, clicking a headline POSTs `open '<url>'` to Übersicht's local `/run/` endpoint (a same-origin request, which the endpoint allows), which opens the article in your default browser. This works out of the box in Übersicht with no extra configuration.

## Installation

- Download the [repository](https://github.com/dionmunk/uebersicht-news/archive/master.zip) and extract it.
- Place the `news.widget` folder in your Übersicht extension folder.
- Refresh Übersicht.

## Theming

This widget is theme-aware. Its colors come from CSS custom properties (text, panel tint, status and series colors) with sensible built-in fallbacks, so it looks right on its own. Install the [Theme Controller](https://github.com/dionmunk/uebersicht-theme-controller) widget and this one automatically follows its color scheme and light/dark mode, staying in sync with the rest of the collection.

## License

This work is licensed under a [Creative Commons Attribution-NonCommercial 4.0 International License](https://creativecommons.org/licenses/by-nc/4.0/).
