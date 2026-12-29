# Saint-Evens DNS and hosting

Last verified: 2026-11-26.

## Summary

| Name | Role |
|------|------|
| `saintevens.com` / `www` | Brochure site. Cloudflare → Caddy on the La Tanda validator (`34.170.16.225`), same box as `codesalvage.dev`. |
| `saintevens.net` / `www` | 301 redirect to `https://saintevens.com` at Cloudflare. Mail stays on Google. |
| Mail (`@saintevens.com`, `@saintevens.net`) | Google. DNS-only records. Not proxied. |

Registrations stay at **Network Solutions**. Authoritative DNS is **Cloudflare** (same account as `codesalvage.dev`). Google Cloud DNS zones for both names were deleted after cutover. Production Gozong Apache no longer serves these names.

## Path

```
Visitor
  → Cloudflare (proxy + public TLS)
    → Caddy on latanda-validator 34.170.16.225  (/data/latanda-stack)
      → /data/latanda-stack/www/saintevens/   for saintevens.com
```

`saintevens.net` never reaches Caddy for normal requests. A Cloudflare dynamic redirect answers first.

## Cutover (2026-11-26)

What changed:

1. Live docroot copied from `gozong:/var/www/saintevens.com` to `/data/latanda-stack/www/saintevens/`.
2. Caddyfile backed up as `Caddyfile.bak-saintevens-20261126T080231Z`, then a `saintevens.com, www.saintevens.com` site block added. Reloaded with `caddy reload` (container not recreated).
3. Cloudflare zones created on the codesalvage.dev account using `CLOUDFLARE_API_KEY`.
4. Google Cloud DNS TTLs lowered, then Network Solutions nameservers set to Cloudflare.
5. After public NS showed Cloudflare and HTTPS checks passed: load-balancer cert `saintevens-com-le2` removed; Apache `saintevens.com` vhost disabled; `/var/www/saintevens.com` removed; Cloud DNS zones `saintevens-com` and `saintevens-net` deleted from project `peak-sunset-438810-f1`.

What did **not** change:

- Registrar: Network Solutions for both `.com` and `.net`.
- Gozong production load balancer IP `34.49.14.217` still serves Gozong names only.
- Mailboxes remain at Google. DNS moved; mail did not.

## Nameservers

Both zones use the same pair:

- `apollo.ns.cloudflare.com`
- `tara.ns.cloudflare.com`

Replace any leftover Google nameservers (`ns-cloud-a*` for `.com`, `ns-cloud-b*` for `.net`) with those two at Network Solutions.

## Cloudflare — `saintevens.com`

Zone status: active. SSL/TLS: **Full (strict)**. Always Use HTTPS: on.

| Type | Name | Content | Proxy |
|------|------|---------|-------|
| A | `saintevens.com` | `34.170.16.225` | Proxied |
| A | `www` | `34.170.16.225` | Proxied |
| A | `*` | `216.239.36.21` | DNS only |
| MX | `@` | `smtp.google.com` (priority 1) | DNS only |
| TXT | `@` | `v=spf1 include:_spf.google.com ~all` | DNS only |
| TXT | `@` | `google-site-verification=EB4C5MoOt5qA89oO6ZprTMWQTEX_g-QRaGNhnDBLeXg` | DNS only |
| TXT | `@` | `openai-domain-verification=dv-dWh37wAukf1YcgM3RYrSiH8F` | DNS only |
| TXT | `@` | `v=msv1 t=3cc1d64fc5d046870a7710f1fd801c` | DNS only |
| TXT | `google._domainkey` | Google DKIM public key (see live zone) | DNS only |

Notes:

- Public A answers are Cloudflare anycast (`104.21…` / `172.67…`), not the origin IP. Apex and `www` may show different anycast addresses; both are the same zone.
- The wildcard feeds `smtp`, `imap`, `autodiscover`, and `autoconfig` at `216.239.36.21`. Keep it **DNS only**. If it is proxied, mail hostnames break.
- Do **not** recreate `mail` or `calendar` CNAMEs to `go.domains.live.com`. Those were retired Windows Live custom-domain leftovers. Without them, those labels follow the wildcard.

## Cloudflare — `saintevens.net`

Zone status: active. SSL/TLS: Full. Always Use HTTPS: on.

| Type | Name | Content | Proxy |
|------|------|---------|-------|
| A | `saintevens.net` | `34.170.16.225` | Proxied (redirect answers first) |
| A | `www` | `34.170.16.225` | Proxied |
| A | `ns1` | `98.36.76.246` | DNS only |
| A | `ns2` | `98.36.76.246` | DNS only |
| MX | `@` | Google set: `aspmx.l.google.com` (1), `alt1`/`alt2` (5), `alt3`/`alt4` (10) | DNS only |
| TXT | `@` | SPF + Google + OpenAI verification (see live zone) | DNS only |
| TXT | `google._domainkey` | Google DKIM for `.net` | DNS only |

Redirect rule (`http_request_dynamic_redirect`):

- Match: `saintevens.net` or `www.saintevens.net`
- Action: 301 to `concat("https://saintevens.com", http.request.uri.path)` with query preserved

The old `www` CNAME to `ada1.dyndns.org` was removed on purpose.

## Origin (La Tanda / codesalvage server)

- Host alias: `latanda-validator` → `34.170.16.225`
- Stack: `/data/latanda-stack`
- Caddy container: `latanda-caddy`
- Docroot: `/data/latanda-stack/www/saintevens` → `/srv/www/saintevens` in the container (`./www` mount)
- Caddyfile: `/data/latanda-stack/Caddyfile` (site block `saintevens.com, www.saintevens.com`)
- Reload only: `sudo docker exec latanda-caddy caddy reload --config /etc/caddy/Caddyfile --adapter caddyfile`
- Do not open port 443 to the whole internet for this. Cloudflare already reaches that port for `codesalvage.dev`.

Source of the page content: this git repo (`https://github.com/saintevens/saintevens.com`). After editing, sync the published files to `/data/latanda-stack/www/saintevens` on the validator.

## Production Gozong (what was removed)

Project: `peak-sunset-438810-f1`.

Removed:

- SSL cert `saintevens-com-le2` from `gozong-url-map-target-proxy` (proxy still has `gozong-wildcard-20261219` and `gozong-biz-managed`)
- Apache site `saintevens.com.conf`
- Docroot `/var/www/saintevens.com` (tarball backup on the host: `/home/gozong/saintevens.com-docroot-20261126T081531Z.tgz`)
- Cloud DNS managed zones `saintevens-com` and `saintevens-net`

Gozong domain names and DNS are owned by the Domain Operations bot. `gozong.com` and `gozong.biz` are retired (HTTP 410; deeper `gozong.com` paths return 404).

## Checks

```bash
dig @1.1.1.1 +short saintevens.com NS
dig @1.1.1.1 +short saintevens.com A          # Cloudflare anycast
dig @1.1.1.1 +short saintevens.com MX         # 1 smtp.google.com.
dig @1.1.1.1 +short smtp.saintevens.com A     # 216.239.36.21
curl -sI https://saintevens.com/              # 200, server: cloudflare
curl -sI https://www.saintevens.com/
curl -sI https://saintevens.net/              # 301 → https://saintevens.com/
curl -sI https://www.saintevens.net/
```

If this Mac still shows apex as `34.49.14.217` after a nameserver change:

```bash
sudo dscacheutil -flushcache
sudo killall -HUP mDNSResponder
```

`dig` can be right while `ping` is still wrong until that flush.

## Credentials

- Cloudflare API: environment variable `CLOUDFLARE_API_KEY` (Bearer). Same account as `codesalvage.dev`. Do not print the value.
- GCP for old LB/DNS work: project `peak-sunset-438810-f1` (Gozong). Validator host is project `crypto-fleet`.
