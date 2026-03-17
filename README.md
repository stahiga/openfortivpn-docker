# openfortivpn-docker

When activating Fortinet VPN, local network route get hijacked. This container keeps the local network free from contamination, and retains the connectivity by port-forwarding.

Fortinet VPNによるローカルネットワークの遮断を回避するためのコンテナです。VPN接続をコンテナ内に隔離しつつ、ポートフォワードによって外部との通信を確保します。
二段階認証トークンの入力もサポートしています。

## Usage

### Requirements
- Docker
- `ppp` kernel module available on the host (`modprobe ppp_async`)

### Build

```bash
git clone https://github.com/stahiga/openfortivpn-docker.git
cd openfortivpn-docker
sudo docker build -t forti-tunnel .
```

### Configuration

1. Copy the example config and fill in credentials:
```bash
cp fortivpn-template.conf.example fortivpn.conf
```

2. Edit `fortivpn.conf`:

```
host = VPN_HOST_OR_IP
port = 443
username = USERNAME
password = PASSWORD
trusted-cert = TRUSTED_CERT_FINGERPRINT
```

### Run (requires sudo)

```bash
sudo ./run-docker.sh
```

Or ith environment variables and custom config file:

```bash
LOCAL_PORT=2222 TARGET_HOST=internal.host TARGET_PORT=22 sudo ./run-docker.sh -c /path/to/custom.conf
```
After the VPN connects, enter 2FA token when prompted. 

The tunnel will be available at `127.0.0.1:LOCAL_PORT`.

For example:
```bash
ssh -p 2222 username@127.0.0.1
```


