#!/bin/bash
# Google News RSS → tab-tagged lines for news.widget:
#   <tab>\t<title>\t<source>\t<pubDate>\t<link>
#
# Local:  either a link YOU provide (LOCAL_URL — recommended, for accurate local
#         coverage), or, if left blank, a Google News search for your IP-detected
#         city (via ipinfo.io). US/World use fixed Google News topic ids. No API key.
# The widget refreshes this hourly and caps each tab to its item limit.

UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15"
N=14                       # fetched per feed; the widget filters noise + caps display
RSS="https://news.google.com/rss"

# --- Local news source ---------------------------------------------------------
# BEST: paste the Google News link for your area here. On news.google.com, open the
# local section it suggests for you, then copy the page URL — e.g.
#   https://news.google.com/topics/XXXX/sections/YYYY?hl=en-US&gl=US&ceid=US:en
# The normal page URL is fine; this script converts it to the RSS feed automatically.
# Any other RSS feed URL (e.g. your local paper's) also works.
LOCAL_URL=""

# Fallback (only used when LOCAL_URL is empty): pin your city, or leave blank to
# auto-detect it from your IP.
CITY=""

parse() {  # $1 = tab key; reads an RSS document on stdin
  KEY="$1" NMAX="$N" perl -0777 -ne '
    my $k = $ENV{KEY}; my $max = $ENV{NMAX}; my $n = 0;
    while (/<item>(.*?)<\/item>/sg) {
      last if $n >= $max;
      my $it = $1;
      my ($t) = $it =~ /<title>(.*?)<\/title>/s; next unless defined $t and length $t;
      my ($s) = $it =~ /<source[^>]*>(.*?)<\/source>/s; $s = "" unless defined $s;
      my ($p) = $it =~ /<pubDate>(.*?)<\/pubDate>/s;   $p = "" unless defined $p;
      my ($l) = $it =~ /<link>(.*?)<\/link>/s;         $l = "" unless defined $l;
      for my $x ($t, $s, $p, $l) { $x =~ s/[\t\r\n]+/ /g; }
      print "$k\t$t\t$s\t$p\t$l\n"; $n++;
    }'
}

# --- Local ---------------------------------------------------------------------
if [ -n "$LOCAL_URL" ]; then
  # A Google News *page* URL → its RSS feed (insert /rss/ after the host). Any
  # other feed URL (already-RSS, or a local paper's) is passed through unchanged.
  localurl="$LOCAL_URL"
  case "$localurl" in
    https://news.google.com/rss/*) ;;
    https://news.google.com/*) localurl="${localurl/news.google.com\//news.google.com/rss/}" ;;
  esac
  curl -s --max-time 8 -A "$UA" "$localurl" | parse local
else
  # Auto-detect the city and search Google News for it.
  [ -z "$CITY" ] && CITY=$(curl -s --max-time 6 https://ipinfo.io/json | sed -nE 's/.*"city": *"([^"]*)".*/\1/p')
  [ -z "$CITY" ] && CITY="United States"
  curl -s --max-time 8 -A "$UA" -G "$RSS/search" \
    --data-urlencode "q=\"$CITY\"" \
    --data-urlencode "hl=en-US" --data-urlencode "gl=US" --data-urlencode "ceid=US:en" \
    | parse local
fi

# Fixed Google News category topics: "tabkey|topic-id". To add or reorder tabs,
# edit this list AND the `tabs` array in index.coffee (keys must match).
topics=(
  "top|CAAqJggKIiBDQkFTRWdvSUwyMHZNRFZxYUdjU0FtVnVHZ0pWVXlnQVAB"
  "us|CAAqIggKIhxDQkFTRHdvSkwyMHZNRGxqTjNjd0VnSmxiaWdBUAE"
  "world|CAAqJggKIiBDQkFTRWdvSUwyMHZNRGx1YlY4U0FtVnVHZ0pWVXlnQVAB"
  "business|CAAqJggKIiBDQkFTRWdvSUwyMHZNRGx6TVdZU0FtVnVHZ0pWVXlnQVAB"
  "tech|CAAqJggKIiBDQkFTRWdvSUwyMHZNRGRqTVhZU0FtVnVHZ0pWVXlnQVAB"
  "entertainment|CAAqJggKIiBDQkFTRWdvSUwyMHZNREpxYW5RU0FtVnVHZ0pWVXlnQVAB"
  "sports|CAAqJggKIiBDQkFTRWdvSUwyMHZNRFp1ZEdvU0FtVnVHZ0pWVXlnQVAB"
  "science|CAAqJggKIiBDQkFTRWdvSUwyMHZNRFp0Y1RjU0FtVnVHZ0pWVXlnQVAB"
  "health|CAAqIQgKIhtDQkFTRGdvSUwyMHZNR3QwTlRFU0FtVnVLQUFQAQ"
)
for entry in "${topics[@]}"; do
  curl -s --max-time 8 -A "$UA" "$RSS/topics/${entry##*|}?hl=en-US&gl=US&ceid=US:en" | parse "${entry%%|*}"
done
