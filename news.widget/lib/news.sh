#!/bin/bash
# Google News RSS → tab-tagged lines for news.widget:
#   <tab>\t<title>\t<source>\t<pubDate>
#
# Local:  the Google News SEARCH feed for the IP-detected city (ipinfo.io), the
#         same location source the weather widget uses. Pin CITY below to override.
#         (The old curated Cedar City topic id was CAAqHAgKIhZDQklTQ2pvSWJHOWpZV3hmZGpJb0FBUAE.)
# US/World: fixed Google News topic ids.
# No API key. The widget refreshes this hourly and caps each tab to its item limit.

UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15"
N=14                       # fetched per feed; the widget filters noise + caps display
RSS="https://news.google.com/rss"

# --- Local location: auto-detect via IP unless CITY is pinned here --------------
CITY=""
[ -z "$CITY" ] && CITY=$(curl -s --max-time 6 https://ipinfo.io/json | sed -nE 's/.*"city": *"([^"]*)".*/\1/p')
[ -z "$CITY" ] && CITY="United States"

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

# Local — search for the detected city (dynamic by location)
curl -s --max-time 8 -A "$UA" -G "$RSS/search" \
  --data-urlencode "q=\"$CITY\"" \
  --data-urlencode "hl=en-US" --data-urlencode "gl=US" --data-urlencode "ceid=US:en" \
  | parse local

# US
curl -s --max-time 8 -A "$UA" "$RSS/topics/CAAqIggKIhxDQkFTRHdvSkwyMHZNRGxqTjNjd0VnSmxiaWdBUAE?hl=en-US&gl=US&ceid=US:en" | parse us
# World
curl -s --max-time 8 -A "$UA" "$RSS/topics/CAAqJggKIiBDQkFTRWdvSUwyMHZNRGx1YlY4U0FtVnVHZ0pWVXlnQVAB?hl=en-US&gl=US&ceid=US:en" | parse world
