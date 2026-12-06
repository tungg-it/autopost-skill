# Publish through a real browser, not platform APIs

Posts are published by an agent driving a browser session the user has logged into by hand, never through official platform APIs. Platform APIs gate posting behind app review, business verification, and per-Destination-kind restrictions (e.g. personal profiles and groups are largely unreachable), and each needs its own token lifecycle; the browser reaches every Destination a human can. We accept the cost: publishing flows break when a Platform changes its UI, and must be maintained per Platform.
