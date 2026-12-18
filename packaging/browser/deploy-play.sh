#!/bin/bash
# Builds the browser version and puts it at /play/ on the AWS test server.
# Updates the running server, or starts a new one with deploy-aws.sh if there is none.
#   packaging/browser/deploy-play.sh           fast build, takes a few minutes
#   AOT=false packaging/browser/deploy-play.sh quick build, the game starts and runs slower
#   BUILD=false packaging/browser/deploy-play.sh upload the build that is already in .web/publish (repacks the mod files)
set -euo pipefail
cd "$(dirname "$0")/../.."

export PATH="$HOME/.dotnet:$PATH"
STATE="${STATE:-$HOME/.config/historia-aws}"
CONTENT="${CONTENT:-$HOME/.config/openra/Content}"
SITE=.web/publish/wwwroot

if [ -n "$(git ls-files --unmerged)" ]; then
	echo "A merge is in progress: finish it first, or half-merged files go live"
	exit 1
fi

if [ "${BUILD:-true}" = true ]; then
	echo "Building..."
	rm -rf .web/publish
	dotnet publish OpenRA.Web -c Release -p:Aot="${AOT:-true}" -v quiet -clp:ErrorsOnly
fi
python3 OpenRA.Web/pack.py "$SITE/game.data" "$CONTENT"

# Caddy sends these instead of compressing on every request
find "$SITE" -type f ! -name '*.png' ! -name '*.gz' -print0 | xargs -0 -P"$(nproc)" -n1 gzip -kf9

# A running server that answers over SSH needs nothing from AWS: the AWS login lasts only a day, the server longer
reachable() {
	[ -f "$STATE/latest" ] || return 1
	# shellcheck disable=SC1091
	. "$STATE/latest"
	ssh -i "$key" -o UserKnownHostsFile="$STATE/known_hosts" -o ConnectTimeout=10 -o BatchMode=yes -o LogLevel=ERROR "ubuntu@$ip" true 2> /dev/null
}

if reachable; then
	echo "The server answers over SSH; AWS is not needed"
else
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

	# SSH is open only to the address the server was made from. If this machine's address has changed, move the rule.
	mine="$(curl -fsS https://checkip.amazonaws.com)/32"
	allowed="$(aws ec2 describe-security-groups --group-ids "$security_group" \
		--query 'SecurityGroups[0].IpPermissions[?FromPort==`22`].IpRanges[].CidrIp' --output text)"
	if [ "$allowed" != "$mine" ]; then
		echo "Allowing SSH from $mine instead of $allowed..."
		aws ec2 authorize-security-group-ingress --group-id "$security_group" --protocol tcp --port 22 --cidr "$mine" > /dev/null
		for old in $allowed; do
			aws ec2 revoke-security-group-ingress --group-id "$security_group" --protocol tcp --port 22 --cidr "$old" > /dev/null
		done
		sleep 3
	fi
fi

SSH="ssh -i $key -o UserKnownHostsFile=$STATE/known_hosts -o ConnectTimeout=10 -o LogLevel=ERROR"
echo "Uploading..."
rsync -a --delete -e "$SSH" "$SITE/" "ubuntu@$ip:site/"

# The quiz helper asks Claude through the gateway named in $STATE/tutor-gateway (an address, kept out of git).
# Without that file the quiz works and says the helper is not available.
gateway="$(cat "$STATE/tutor-gateway" 2> /dev/null || true)"
rsync -a -e "$SSH" tools/historia/tutor/server.py "ubuntu@$ip:tutor/"

# Our own domain, if there is one ($STATE/domain): its front page is the game. Only once its name leads to this
# server, or Caddy would ask for a certificate it cannot get.
# Asked from the root down, as the certificate authority does: public resolvers keep old answers for hours.
domain="$(cat "$STATE/domain" 2> /dev/null || true)"
names="" origins="$url" site=""
if [ -n "$domain" ]; then
	for name in "$domain" "www.$domain"; do
		if [ "$(dig +trace A "$name" | awk -v n="$name." '$1 == n && $4 == "A" { print $5 }' | tail -1)" = "$ip" ]; then
			names="${names:+$names, }$name" origins="$origins,https://$name"
		else
			echo "Leaving out $name: it does not lead to $ip yet"
		fi
	done
fi
if [ -n "$names" ]; then
	site="$names {
	redir / /play/
	import play
	handle {
		redir * /play/
	}
}"
fi

$SSH "ubuntu@$ip" bash -s <<REMOTE
set -e
cat > ~/Caddyfile.new <<CADDY
(play) {
	redir /play /play/
	handle_path /play/* {
		header Cache-Control no-cache
		root * /site
		file_server {
			precompressed gzip
		}
	}
	handle /tutor {
		reverse_proxy tutor:8140
	}
}

${url#https://} {
	import play
	handle {
		reverse_proxy game:3000
	}
}

$site
CADDY
# A mistake in here would take the whole site down: try it before the running one is replaced
sudo docker run --rm -v ~/Caddyfile.new:/etc/caddy/Caddyfile:ro caddy:2 caddy validate --config /etc/caddy/Caddyfile > /tmp/caddy.log 2>&1 || { tail -1 /tmp/caddy.log; exit 1; }
mv ~/Caddyfile.new ~/Caddyfile

sudo docker rm -f tutor > /dev/null 2>&1 || true
if [ -n "$gateway" ]; then
	sudo docker run -d --name tutor --network historia --restart unless-stopped --memory 256m --read-only --tmpfs /tmp --user 1000:1000 \
		-e HISTORIA_TUTOR_GATEWAY="$gateway" -e HISTORIA_TUTOR_ORIGINS="$origins" -e HISTORIA_TUTOR_BIND=0.0.0.0 -e HISTORIA_QUIZ_DIR=/site/quiz \
		-v ~/tutor:/tutor:ro -v ~/site:/site:ro python:3.12-slim python3 /tutor/server.py > /dev/null
fi

# Keep the HTTPS certificate: new ones are rate limited
[ -d ~/caddydata ] || sudo docker cp web:/data ~/caddydata
sudo docker rm -f web > /dev/null
sudo docker run -d --name web --network historia --restart unless-stopped -p 80:80 -p 443:443 \
	-v ~/Caddyfile:/etc/caddy/Caddyfile:ro -v ~/site:/site:ro -v ~/caddydata:/data caddy:2 > /dev/null
REMOTE

# Check that visitors get this build, with no login (the stream at / keeps its login)
main="$(curl -fsS --retry 10 --retry-delay 2 --retry-all-errors --compressed "$url/play/_framework/dotnet.js" | sha1sum)"
[ "$main" = "$(sha1sum < "$SITE/_framework/dotnet.js")" ] || { echo "The site does not serve the new build"; exit 1; }
[ "$(curl -s -o /dev/null -w '%{http_code}' "$url/play/")" = 200 ] || { echo "The site does not open without a login"; exit 1; }
echo "Live at $url/play/${names:+ and https://$domain}"
