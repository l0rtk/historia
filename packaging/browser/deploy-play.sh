#!/bin/bash
# Builds the browser version and puts it at /play/ on the AWS test server.
# Updates the running server, or starts a new one with deploy-aws.sh if there is none.
#   packaging/browser/deploy-play.sh           fast build, takes a few minutes
#   AOT=false packaging/browser/deploy-play.sh quick build, the game starts and runs slower
set -euo pipefail
cd "$(dirname "$0")/../.."

export PATH="$HOME/.dotnet:$PATH"
STATE="${STATE:-$HOME/.config/historia-aws}"
CONTENT="${CONTENT:-$HOME/.config/openra/Content}"
SITE=.web/publish/wwwroot

echo "Building..."
rm -rf .web/publish
dotnet publish OpenRA.Web -c Release -p:Aot="${AOT:-true}" -v quiet -clp:ErrorsOnly
python3 OpenRA.Web/pack.py "$SITE/game.data" "$CONTENT"

# Caddy sends these instead of compressing on every request
find "$SITE" -type f ! -name '*.png' -print0 | xargs -0 -P"$(nproc)" -n1 gzip -kf9

running() {
	[ -f "$STATE/latest" ] || return 1
	# shellcheck disable=SC1091
	. "$STATE/latest"
	local found
	found="$(aws ec2 describe-instances --filters "Name=instance-id,Values=$instance" "Name=instance-state-name,Values=running" \
		--query 'Reservations[].Instances[].InstanceId' --output text)"
	[ "$found" = "$instance" ]
}

# Fail here, rather than starting a second server, if AWS can't be reached
aws sts get-caller-identity > /dev/null

if ! running; then
	echo "No running server, starting one..."
	packaging/browser/deploy-aws.sh
	running
fi

SSH="ssh -i $key -o UserKnownHostsFile=$STATE/known_hosts -o ConnectTimeout=10 -o LogLevel=ERROR"
echo "Uploading..."
rsync -a --delete -e "$SSH" "$SITE/" "ubuntu@$ip:site/"

$SSH "ubuntu@$ip" bash -s <<REMOTE
set -e
HASH="\$(sudo docker run --rm caddy:2 caddy hash-password --plaintext '$password')"
cat > ~/Caddyfile <<CADDY
${url#https://} {
	redir /play /play/
	handle_path /play/* {
		basic_auth {
			$user \$HASH
		}
		header Cache-Control no-cache
		root * /site
		file_server {
			precompressed gzip
		}
	}
	handle {
		reverse_proxy game:3000
	}
}
CADDY

# Keep the HTTPS certificate: new ones are rate limited
[ -d ~/caddydata ] || sudo docker cp web:/data ~/caddydata
sudo docker rm -f web > /dev/null
sudo docker run -d --name web --network historia --restart unless-stopped -p 80:80 -p 443:443 \
	-v ~/Caddyfile:/etc/caddy/Caddyfile:ro -v ~/site:/site:ro -v ~/caddydata:/data caddy:2 > /dev/null
REMOTE

# Check that visitors get this build, and only with the password
main="$(curl -fsS --retry 10 --retry-delay 2 --retry-all-errors --compressed -u "$user:$password" "$url/play/_framework/dotnet.js" | sha1sum)"
[ "$main" = "$(sha1sum < "$SITE/_framework/dotnet.js")" ] || { echo "The site does not serve the new build"; exit 1; }
[ "$(curl -s -o /dev/null -w '%{http_code}' "$url/play/")" = 401 ] || { echo "The site is not password protected"; exit 1; }
echo "Live at $url/play/ (login $user / $password)"
