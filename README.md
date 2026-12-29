# nanoDNS Max for PS5

A modified version of [nanoDNS](https://github.com/drakmor/nanoDNS) by Drakmor, under the
same GPL-3.0 license. Modified 2026-12-29. It blocks every name under these Sony domains:
`playstation.com`, `playstation.net`, `psndl.net`, `sonyentertainmentnetwork.com`.

## What changed

- `strict=1` (default): Sony names are blocked in the code itself, so a missing rule or an
  `[exceptions]` entry cannot let one through. Set `strict=0` to use only your own rules.
- The original's default exceptions (`ena.net`, `post.net`, `stun`, `feature.api`) are gone.
- `sonyentertainmentnetwork.com` is blocked as well.
- Queries holding more than one name are refused instead of forwarded unchecked.
- Settings live in `/data/nanodns-max`, so an old nanoDNS config is not picked up.
- It stops a running original nanoDNS on the PS5, because both need port 53.

## Limits

- It only works while the payload is running. It cannot filter anything during boot, before
  you load it. For that, set the PS5's DNS to `127.0.0.1` with no other DNS server, or block
  the domains on the router (`sony-blocklist.txt`).
- DNS blocking does not stop connections made straight to an IP address.
- PSN sign-in, the store, online play and the PSN connection test will not work.
- The PS4 build has not been tested.

## Quick start

`ready-to-use/nanodns-max.elf` is already built. With the PS5's ELF loader running:

```sh
git clone https://github.com/cinesnappa/nanoDNS-Max
cd nanoDNS-Max/ready-to-use
./send-to-ps5.sh PS5_IP
```

On Windows, run this in the same folder:

```powershell
powershell -ExecutionPolicy Bypass -File send-to-ps5.ps1 PS5_IP
```

## Build

```sh
export PS5_PAYLOAD_SDK=/opt/ps5-payload-sdk
make
```

PS4 build:

```sh
export PS4_PAYLOAD_SDK=/opt/ps4-payload-sdk
make -f Makefile.ps4
```

## Deploy

```sh
make test PS5_HOST=<ps5-ip-or-hostname>
```

PS4 deploy:

```sh
make -f Makefile.ps4 test PS4_HOST=<ps4-ip-or-hostname>
```

## Config

At startup the payload uses the directory `/data/nanodns-max`.
The config file path is `/data/nanodns-max/nanodns.ini`.
If the file does not exist, it creates one with defaults:

```ini
[general]
log=/data/nanodns-max/nanodns.log
debug=0
quiet=0
strict=1
bind=127.0.0.1
bind6=::1

[upstream]
server=1.1.1.1
server=8.8.8.8
server=77.88.8.8
timeout_ms=1500

[overrides]
# Whole Sony domains
playstation.com=0.0.0.0
*.playstation.com=0.0.0.0
*.playstation.com.*=0.0.0.0
playstation.net=0.0.0.0
*.playstation.net=0.0.0.0
*.playstation.net.*=0.0.0.0
psndl.net=0.0.0.0
*.psndl.net=0.0.0.0
*.psndl.net.*=0.0.0.0
sonyentertainmentnetwork.com=0.0.0.0
*.sonyentertainmentnetwork.com=0.0.0.0
*.sonyentertainmentnetwork.com.*=0.0.0.0
# Hosts seen in the PS5 boot capture (already covered above, listed for clarity)
fus01.ps5.update.playstation.net=0.0.0.0
sgst.prod.dl.playstation.net=0.0.0.0
ena.net.playstation.net=0.0.0.0
us.np.stun.playstation.net=0.0.0.0
urlconfig.api.playstation.com=0.0.0.0
ps5.np.playstation.net=0.0.0.0
envelope2.np.dl.playstation.net=0.0.0.0
*.rnps.dl.playstation.net=0.0.0.0
gs-sec.ww.np.dl.playstation.net=0.0.0.0
qgve.dl.playstation.net=0.0.0.0
feature-discovery-assets-amd.dl.playstation.net=0.0.0.0
telemetry-console.api.playstation.com=0.0.0.0
# *.example.com=192.168.0.10
# exact.host.local=10.0.0.42

[exceptions]
# Empty on purpose. Sony names here are ignored while strict=1
# example.com
```

Override masks use shell-style wildcard matching with `*`, `?`, bracket classes
like `[abc]`, ranges like `[a-z]`, and negated classes like `[!0-9]`, for example:

- `*.example.com`
- `api??.test.local`
- `exact.host.local`

`debug=0` disables mirrored output to console and `klog`, but the file specified by
`log=` still receives all requests and responses. The log file is overwritten on
each startup.

`quiet=1` disables popup notifications. The default is `quiet=0`, so startup
notifications are shown.

`bind=` sets the local IPv4 address used by the IPv4 listening socket. The default is `127.0.0.1`.
Use `bind=0.0.0.0` to listen on all local IPv4 interfaces.

`bind6=` sets the local IPv6 address used by the IPv6 listening socket. The default is `::1`.
Use `bind6=::` to listen on all local IPv6 interfaces.
Use `bind6=off` to disable the IPv6 listener entirely.

Entries in `[upstream]` are attempted in order. `timeout_ms` is the total time budget
for trying the configured upstream servers for a single query.

`server=gateway` uses the network's default gateway, taken from the kernel's routing table
for each query, so it follows the console from one network to another. Most routers answer
DNS there, which makes it the DNS the network itself hands out: a router's own names and
split-horizon records then work, and a network that blocks outside resolvers still answers.
With no default gateway the entry is skipped. Put it first and public resolvers after it:

```ini
[upstream]
server=gateway
server=1.1.1.1
```

Entries in `[exceptions]` are also shell-style masks, one per line. If a query
matches an exception, it is forwarded to upstream DNS and bypasses all local
override rules.
Sony names listed there are ignored while `strict=1`.
