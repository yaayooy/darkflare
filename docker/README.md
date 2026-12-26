# DarkFlare server on QNAP Container Station

This Compose deployment builds the Linux AMD64 server from the repository source.
It listens on HTTPS port 8443 and pins all tunnel sessions to one server-side
TCP destination using `-override-dest`. It does not enable `-allow-direct`.

## 1. Prepare the NAS directory

Create a deployment directory on the QNAP, for example:

```sh
mkdir -p /share/Container/darkflare/certs
```

Clone or download this repository into that directory. Copy `.env.example`
to `.env` and set `DARKFLARE_DEST` to the intended target in `host:port`
format. Do not leave the example destination unless NAS SSH is deliberately
the service you intend to expose.

## 2. Install the Cloudflare Origin Certificate

In Cloudflare, create an Origin Certificate for the tunnel hostname. Place the
certificate and private key in the NAS `certs` directory as:

- `cert.pem`
- `key.pem`

Restrict the private key file permissions on the NAS. Never commit either file
or the `.env` file to Git.

## 3. Configure Cloudflare and the network

- Set the DNS hostname to the NAS public IP and enable the orange-cloud proxy.
- Set Cloudflare SSL/TLS encryption mode to **Full (strict)**.
- Add a Cloudflare Origin Rule, if needed, to use origin port **8443**.
- Forward TCP 8443 on the router to the NAS TCP 8443.
- Restrict inbound TCP 8443 at the router/firewall to Cloudflare published IP
  ranges. Keep those ranges updated. Do not expose the origin port broadly.
- Cloudflare proxying is not a substitute for an origin firewall. The server
  checks for the `Cf-Connecting-Ip` header, which by itself is not proof that
  the peer is Cloudflare.

## 4. Build and start

From the directory containing `compose.yaml`:

```sh
cp .env.example .env
vi .env
sudo docker compose build
docker compose up -d
docker compose logs -f
```

The NAS is x86_64, so the image targets `linux/amd64`. Port 8443 is published
on the NAS. Verify the container starts and that the certificate/key paths are
valid.

## 5. Important security notes

- Set `DARKFLARE_DEST` to one specific trusted TCP service. Avoid a public,
  user-controlled destination; this would turn the server into an open TCP relay.
- The configured destination for this deployment is `192.168.2.222:2222`. Ensure
  this is the intended service and that the port is reachable from the container.
- Do not enable `-allow-direct` in production.
- Do not enable `-debug` when using credentials: the current source logs the
  expected Basic Auth password in debug mode.
- The current server source relies on the presence of the Cloudflare header and
  does not independently authenticate Cloudflare's network. Enforce Cloudflare
  source-IP restrictions at the router/firewall.
- This Compose file intentionally does not mount the Docker socket, host
  network, or privileged capabilities.

## Client

The client runs on the device that needs the tunnel. Point its tunnel URL at
the proxied Cloudflare hostname on port 443 and set its local listener/target
according to the upstream DarkFlare README. The server-side destination is
fixed by `DARKFLARE_DEST`.
