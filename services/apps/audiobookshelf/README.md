# Audiobookshelf

- Runs on LXC 103 `apps`, `/opt/audiobookshelf`, port 13378 (LAN: http://192.168.1.10:13378).
- Public: https://books.kalik8s.com via the `CV` Cloudflare tunnel (terraform route `books`).
- Media: host ZFS dataset `rpool/media/audiobooks` (recordsize 1M, owned by 100000:100000),
  mounted into LXC 103 as `mp0` → `/srv/media` (`pct set 103 -mp0 /rpool/media/audiobooks,mp=/srv/media`).
  Libraries: «Аудиокниги» → /audiobooks, «Подкасты» → /podcasts.
- Root password: `~/.config/audiobookshelf/root.env` on the Mac.
- Cloudflare limits one upload request to 100 MB: upload big books over the LAN/Tailscale address
  or copy them straight into `/rpool/media/audiobooks/audiobooks/<Author>/<Title>/`.
- Update: bump the pinned tag, then `docker compose pull && docker compose up -d` in /opt/audiobookshelf.
