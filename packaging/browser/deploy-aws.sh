#!/bin/bash
# Starts one AWS server that streams Historia to a browser. One player per server.
# The server stays up until you delete it; set HOURS to make it delete itself after that many hours. Needs `make`, `aws login` and the game content.
#   packaging/browser/deploy-aws.sh
set -euo pipefail
cd "$(dirname "$0")/../.."

HOURS="${HOURS:-0}"
TYPE="${TYPE:-c7i.xlarge}"
STATE="${STATE:-$HOME/.config/historia-aws}"
CONTENT="${CONTENT:-$HOME/.config/openra/Content}"
NAME="historia-browser-$(date +%s)"

mkdir -p "$STATE"; chmod 700 "$STATE"
KEY="$STATE/$NAME.key"
ssh-keygen -q -t ed25519 -N "" -C historia -f "$KEY"
PASSWORD="$(openssl rand -hex 12)"
MYIP="$(curl -fsS https://checkip.amazonaws.com)"

cat > "$STATE/$NAME.init" <<INIT
#!/bin/bash
$([ "$HOURS" -gt 0 ] && echo "shutdown -h +$((HOURS * 60))")
echo '$(cat "$KEY.pub")' >> /home/ubuntu/.ssh/authorized_keys
apt-get update && apt-get install -y docker.io docker-buildx rsync && touch /var/lib/historia-ready
INIT

SG="$(aws ec2 create-security-group --group-name "$NAME" --description "Historia browser test" --query GroupId --output text)"
aws ec2 authorize-security-group-ingress --group-id "$SG" --ip-permissions \
	"IpProtocol=tcp,FromPort=22,ToPort=22,IpRanges=[{CidrIp=$MYIP/32}]" \
	"IpProtocol=tcp,FromPort=80,ToPort=80,IpRanges=[{CidrIp=0.0.0.0/0}]" \
	"IpProtocol=tcp,FromPort=443,ToPort=443,IpRanges=[{CidrIp=0.0.0.0/0}]" > /dev/null

ID="$(aws ec2 run-instances --instance-type "$TYPE" --security-group-ids "$SG" \
	--image-id resolve:ssm:/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id \
	--instance-initiated-shutdown-behavior terminate \
	--metadata-options HttpTokens=required,HttpPutResponseHopLimit=1 \
	--block-device-mappings 'DeviceName=/dev/sda1,Ebs={VolumeSize=20,VolumeType=gp3,DeleteOnTermination=true}' \
	--tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$NAME}]" \
	--user-data "file://$STATE/$NAME.init" --query 'Instances[0].InstanceId' --output text)"
echo "Started $ID ($TYPE), security group $SG"
echo "To delete: aws ec2 terminate-instances --instance-ids $ID && aws ec2 wait instance-terminated --instance-ids $ID && aws ec2 delete-security-group --group-id $SG"

aws ec2 wait instance-running --instance-ids "$ID"
IP="$(aws ec2 describe-instances --instance-ids "$ID" --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)"
HOST="${IP//./-}.sslip.io"
SSH="ssh -i $KEY -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=$STATE/known_hosts -o ConnectTimeout=5 -o LogLevel=ERROR"

for _ in $(seq 60); do
	$SSH "ubuntu@$IP" test -f /var/lib/historia-ready 2> /dev/null && break
	sleep 5
done
$SSH "ubuntu@$IP" 'test -f /var/lib/historia-ready && mkdir -p game content'
rsync -az -e "$SSH" --relative bin glsl mods "global mix database.dat" VERSION packaging/browser "ubuntu@$IP:game/"
rsync -az -e "$SSH" "$CONTENT/" "ubuntu@$IP:content/"

$SSH "ubuntu@$IP" bash -s <<REMOTE
set -e
# BBR copes better with unstable connections than the default.
sudo modprobe tcp_bbr
sudo sysctl -qw net.ipv4.tcp_congestion_control=bbr
cd ~/game
sudo docker build -q -f packaging/browser/Dockerfile --build-context content=\$HOME/content -t historia-browser .
sudo docker network create historia
sudo docker run -d --name game --network historia --restart unless-stopped --shm-size=1g \
	-e CUSTOM_USER=player -e PASSWORD=$PASSWORD historia-browser
sudo docker run -d --name web --network historia --restart unless-stopped -p 80:80 -p 443:443 \
	caddy:2 caddy reverse-proxy --from $HOST --to http://game:3000
REMOTE

printf 'url=https://%s\nuser=player\npassword=%s\ninstance=%s\nsecurity_group=%s\nip=%s\nkey=%s\n' \
	"$HOST" "$PASSWORD" "$ID" "$SG" "$IP" "$KEY" | tee "$STATE/latest"
if [ "$HOURS" -gt 0 ]; then echo "The server deletes itself in $HOURS hours. The security group stays (free) until you delete it."; else echo "The server stays up (and costs money) until you delete it."; fi
