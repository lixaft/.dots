#!/usr/bin/env nu
# Print Claude plan usage (5-hour session and 7-day windows) for the tmux
# status bar, e.g. "claude 31% | 36% (00:00)", the reset time being the
# 5-hour window's.
#
# Reads the OAuth token Claude Code stores in ~/.claude/.credentials.json
# (read-only, never printed) and caches the API response so tmux can call
# this every status-interval without hammering the endpoint.

const TTL = 1min
const URL = "https://api.anthropic.com/api/oauth/usage"

# Pick the tmux style matching how much of a window is used.
def style [percent: int, styles: record] {
  if $percent >= 90 {
    $styles.crit
  } else if $percent >= 70 {
    $styles.warn
  } else {
    $styles.normal
  }
}

def fmt [window: record, styles: record] {
  let percent = $window.utilization? | default 0 | math floor
  $"#[(style $percent $styles)]($percent)%"
}

def refresh [credentials: path, cache: path] {
  # Touch first so concurrent tmux clients don't all refresh at once, and so a
  # failing endpoint is retried after the TTL rather than on every redraw.
  touch $cache

  let token = try { open $credentials | get claudeAiOauth.accessToken } catch { return }
  let usage = try {
    http get --max-time 5sec --headers {
      Authorization: $"Bearer ($token)"
      anthropic-beta: "oauth-2025-04-20"
    } $URL
  } catch { return }

  if ($usage.five_hour? | is-not-empty) {
    let tmp = $"($cache).tmp"
    $usage | to json | save --force $tmp
    mv --force $tmp $cache
  }
}

# Usage: nu claude-usage.nu [normal-style] [warn-style] [crit-style]
# Styles are tmux style strings such as "fg=#ffa700".
def main [normal: string = "", warn: string = "", crit: string = ""] {
  let styles = {normal: $normal, warn: $warn, crit: $crit}
  let config_dir = $env.CLAUDE_CONFIG_DIR? | default ($env.HOME | path join .claude)
  let credentials = $config_dir | path join .credentials.json
  let cache_dir = $env.XDG_CACHE_HOME? | default ($env.HOME | path join .cache) | path join tmux-claude-usage
  let cache = $cache_dir | path join usage.json

  if not ($credentials | path exists) { return }
  mkdir $cache_dir

  let stale = not ($cache | path exists) or ((date now) - (ls $cache).0.modified > $TTL)
  if $stale { refresh $credentials $cache }

  let usage = try { open $cache } catch { return }
  if ($usage | is-empty) or ($usage.five_hour? | is-empty) { return }

  # The API returns times jittered around the hour (e.g. 22:59:59.7), so round
  # to the nearest minute.
  let reset = try {
    $usage.five_hour.resets_at | into datetime | $in + 30sec | date to-timezone local | format date "%H:%M"
  } catch { "?" }

  print $"claude (fmt $usage.five_hour $styles)#[($normal)] | (fmt $usage.seven_day $styles)#[($normal)] \(($reset)\)"
}
