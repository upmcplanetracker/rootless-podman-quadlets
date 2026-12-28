# Rootless Podman Quadlets

Simple starting points for running popular self-hosted apps with rootless Podman and systemd.

> **AI warning:** I used Claude heavily to write and clean up these files. Read a file before you run it.

## What this is

- Quadlet files that should start with very few edits. Get it running first, then make it your own.
- Written for Podman 5.3 or newer. I use Ubuntu.

## What this isn't

- **Not hardened.** That's on purpose, see [Harden it later](#harden-it-later).
- **Not ready for the internet.** Put a reverse proxy with https in front first.
- **Not a manual for each app.** The link to the real docs is at the top of every file.

## What's in here

**`apps/`** is one file per app: audiobookshelf, bentopdf, cloudflared, convertx, dozzle, filestash, grocy, homepage, musicbrainz-picard, navidrome, omnitools, pihole, socket-proxy, stirling-pdf, syncthing, uptime-kuma, vaultwarden

**`stacks/`** is one folder per app that comes with friends: adsb, beszel, calibre, crowdsec, ente-auth, immich, minuspod, paperless, pixelprobe, plex, tdarr, vert

In a stack, you need every file in the folder. Anything in `optional/` is an add-on, so copy only what you want.

## How to use them

Once per server:

```bash
sudo apt install podman
sudo loginctl enable-linger $USER          # start at boot without logging in
mkdir -p ~/.config/containers/systemd
git clone https://github.com/upmcplanetracker/rootless-podman-quadlets
cd rootless-podman-quadlets
```

An app:

```bash
cp apps/uptime-kuma.container ~/.config/containers/systemd/
nano ~/.config/containers/systemd/uptime-kuma.container
systemctl --user daemon-reload
systemctl --user start uptime-kuma
```

A stack:

```bash
cp stacks/immich/*.* ~/.config/containers/systemd/
cd ~/.config/containers/systemd
mv immich.env.example immich.env && chmod 600 immich.env
nano immich.env
systemctl --user daemon-reload
systemctl --user start immich-server       # the top of each file says which one to start
```

When you edit, read the notes at the top, change anything that says `YOUR_`, and set your timezone.

Good to know:

- Everything starts at boot by itself. Don't use `systemctl enable`, it doesn't work on Quadlets.
- App data goes in `~/containers/<app>`. Back up that folder. Media stays in `~/Videos`, `~/Music` and so on.
- The first start downloads the image, so it can take a few minutes.
- For automatic image updates: `systemctl --user enable --now podman-auto-update.timer`

## If something doesn't work

- **See the logs:** `journalctl --user -u immich-server -e`
- **"Unit not found":** check the file for typos with `/usr/libexec/podman/quadlet --user --dryrun`
- **Port already in use:** change the first number in `PublishPort=`
- **Permission denied on Fedora or RHEL:** add `:Z` to the end of the `Volume=` lines for app data
- **App can't use the GPU:** run this, then reboot:
  `echo 'SUBSYSTEM=="drm", KERNEL=="renderD*", MODE="0666"' | sudo tee /etc/udev/rules.d/99-render.rules`

## Harden it later

Once an app works, add these under `[Container]` one at a time and restart after each. If it breaks, take that one back out. (`Memory=` needs Podman 5.5.)

```ini
NoNewPrivileges=true
DropCapability=all
ReadOnly=true
Memory=2G
```

## Hobby project

I'm a hobbyist. This isn't meant for sale, and I never intend to make money from this repository. No thanks needed: I'm not doing this for attention.
