"""Summarize Draw Point's optional shot log (Data/modsdata/drawpoint_shots.json).

Usage: python -I tools/shot_report.py <drawpoint_shots.json> [--session "YYYY-MM-DD HH:MM:SS"]
       [--min-gap MS] [--shots]

Reports, per weapon and camera profile:
  - the fire threshold: the longest hold that did not spend an arrow and the shortest that did,
    and whether the configured early tick falls between them. A miss pressed within --min-gap ms
    of the previous release is set aside: the game may still have been readying the last arrow, so
    the real draw was shorter than the logged hold. A rushed hold that fired still counts, since
    its real draw was no longer than the hold;
  - damage by draw: the first drop in the targeted enemy's health after release, per target,
    grouped by how far the hold reached toward full charge;
  - frame times seen while holding Attack.
Damage readings come from the HUD enemy health bar. Other players' damage, damage over time,
critical hits and target changes all show up in it, so compare shots on the same target and
treat single readings with care.
"""

import argparse
import json
import statistics
from collections import defaultdict


def load(path):
    with open(path, encoding="utf-8") as handle:
        return json.load(handle)["shots"]


def first_drop(shot):
    """Health lost by the first decrease within 1.5 s of release, or None."""
    start = shot.get("healthAtRelease", -1)
    if start is None or start < 0:
        return None
    for since, health in shot.get("healthChanges", []):
        if since > 1500:
            break
        if 0 <= health < start:
            return round(start - health, 1)
        if health < 0:
            break
    return None


def is_rushed(shot, min_gap):
    """True when the press came soon after the previous release. Older shots lack the field."""
    since = shot.get("sinceReleaseMs")
    return since is not None and since < min_gap


def draw_bucket(hold, full):
    if not full:
        return "?"
    share = hold / full
    if share < 0.5:
        return "<50%"
    if share < 0.75:
        return "50-75%"
    if share < 1:
        return "75-100%"
    return "full"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("log")
    parser.add_argument("--session", help="only shots from this session start time")
    parser.add_argument("--min-gap", type=int, default=2000,
                        help="set aside misses pressed sooner than this many ms after the last release (default 2000)")
    parser.add_argument("--shots", action="store_true", help="also list every shot")
    args = parser.parse_args()

    shots = load(args.log)
    sessions = sorted({s.get("session", "?") for s in shots})
    if args.session:
        shots = [s for s in shots if s.get("session") == args.session]
    print("%d shots in %d session(s): %s" % (len(shots), len(sessions), ", ".join(sessions)))

    groups = defaultdict(list)
    for s in shots:
        groups[(s.get("weapon") or s.get("bow"), "first" if s.get("firstPerson") else "third")].append(s)

    for (weapon, camera), group in sorted(groups.items()):
        print("\n== %s, %s person: %d shots" % (weapon, camera, len(group)))
        rushed = sorted(s["holdMs"] for s in group if not s.get("fired") and is_rushed(s, args.min_gap))
        misses = sorted(s["holdMs"] for s in group if not s.get("fired") and not is_rushed(s, args.min_gap))
        hits = sorted(s["holdMs"] for s in group if s.get("fired"))
        early = sorted({s.get("earlyMs") for s in group if s.get("earlyMs") is not None})
        longest_miss = misses[-1] if misses else None
        shortest_hit = hits[0] if hits else None
        print("  no arrow: %s" % (misses or "none"))
        if rushed:
            print("  set aside: %s (no arrow, pressed under %d ms after the last release)" % (rushed, args.min_gap))
        print("  fired:    %d shots, shortest %s ms" % (len(hits), shortest_hit))
        overlap = [h for h in hits if longest_miss is not None and h <= longest_miss]
        if overlap:
            print("  ! holds that fired at or below the longest miss: %s (interruptions or misreads)" % overlap)
        if longest_miss is not None and shortest_hit is not None:
            print("  threshold: above %d ms, at most %d ms" % (longest_miss, shortest_hit))
        frame = statistics.median([s["avgFrameMs"] for s in group if "avgFrameMs" in s] or [33])
        for value in early:
            if value == 0:
                verdict = "tick off"
            elif longest_miss is not None and value <= longest_miss:
                verdict = "TOO EARLY: a hold this long did not fire"
            elif longest_miss is not None and value - longest_miss < frame:
                verdict = "borderline: within one frame (%g ms) of a hold that did not fire" % frame
            elif shortest_hit is not None and value > shortest_hit:
                verdict = "later than a hold that fired (%d ms)" % shortest_hit
            else:
                verdict = "consistent with the data"
            print("  configured tick %s ms: %s" % (value, verdict))

        by_target = defaultdict(lambda: defaultdict(list))
        for s in group:
            drop = first_drop(s)
            if drop is not None and s.get("fired"):
                by_target[s.get("target") or "?"][draw_bucket(s["holdMs"], s.get("fullMs"))].append(drop)
        if by_target:
            print("  damage, first health drop in %% of target health (median, count):")
            for target, buckets in sorted(by_target.items()):
                cells = []
                for bucket in ("<50%", "50-75%", "75-100%", "full", "?"):
                    if buckets.get(bucket):
                        cells.append("%s %.1f (%d)" % (bucket, statistics.median(buckets[bucket]), len(buckets[bucket])))
                print("    %-36s %s" % (target[:36], "  ".join(cells)))

        frames = [s["slowestFrameMs"] for s in group if "slowestFrameMs" in s]
        averages = [s["avgFrameMs"] for s in group if "avgFrameMs" in s]
        if frames:
            print("  frames while holding: typical %s ms, slowest %s ms" % (statistics.median(averages), max(frames)))

    if args.shots:
        print("\nat                   weapon                hold    gap  fired  health  first drop  target")
        for s in shots:
            gap = s.get("sinceReleaseMs")
            print("%-20s %-20s %5d  %5s  %-5s  %6s  %10s  %s" % (
                s.get("at", ""), (s.get("weapon") or s.get("bow"))[:20], s["holdMs"], "-" if gap is None else gap,
                "yes" if s.get("fired") else "no",
                s.get("healthAtRelease", ""), first_drop(s) if first_drop(s) is not None else "-", s.get("target", "")))


if __name__ == "__main__":
    main()
