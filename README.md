# Strømmekalkulator

![Strømmekalkulator](docs/preview.png)

Calculator for Norwegian streaming services. Pick services, tiers, and add-ons and see the monthly and yearly total.

Not affiliated with any of the providers. Prices are best-effort and may be out of date; always check with the provider before subscribing.

## Quick start

The page fetches `data.json` and `exchange-rate.json`, so open it through a static server rather than from `file://`:

```sh
python3 -m http.server
```

Then visit http://localhost:8000.

## About

Pick any combination of services for a monthly and yearly total, and filter by sport (football, winter sports, tennis, Formel 1, etc.). The current selection is encoded in the URL hash, so the link is shareable. It is vanilla HTML, CSS, and JS with no build step and no dependencies.

## Data

Prices live in `data.json`. Each service has a `lastChecked` date that I bump manually when I verify prices; the footer's "Sist oppdatert" label follows the most recent date across all services. Non-NOK prices convert at the EUR/NOK rate `scripts/build-site.sh` fetches at each deploy and on the 1st of each month; the committed `exchange-rate.json` is the rate for local runs.

Provider logos are 72x72 PNGs in `logos/`, named after the service id, so the page loads nothing from another host. The validator refuses a `favicon` that is not a file there.

Validate `data.json` before committing (CI runs the same check):

```sh
node scripts/validate.mjs
```

`ui.css` is a copy of the stylesheet in [ui-foundation](https://codefloe.com/polybjorn/ui-foundation), taken unedited from the release its first line names; it draws the dialogs, the tabs and the option rows. Replace the whole file from a newer tag rather than editing it, and keep the page's own CSS in `@layer app`. CI checks the copy and the page against it with that release's `tools/app_check.py`. To run the check yourself, clone the tag and use the command in `.forgejo/workflows/ci.yml`, with `https://codefloe.com/polybjorn/ui-foundation.git` as `--repo`.

When a change touches the served files, CI also runs [site-audit](https://codefloe.com/polybjorn/site-audit) over the page as Pages serves it: Lighthouse accessibility, best practices and SEO must stay at 100 on phone and desktop, alongside the layout, contrast and crawl checks.

## Requirements

A browser and any static file server. Node is only needed for `scripts/validate.mjs`.
