#!/bin/bash
echo "=== NetGuard Startup ==="

echo "[1/4] Attente ONOS (port 8181)..."
until nc -z localhost 8181 2>/dev/null; do
    echo "  En attente..."
    sleep 5
done
echo "  ONOS prêt !"

echo "[2/4] Activation des apps..."
for app in org.onosproject.netconf org.onosproject.drivers org.onosproject.drivers.netconf org.onosproject.drivers.cisco.netconf; do
    curl -s -X POST \
        "http://localhost:8181/onos/v1/applications/$app/active" \
        -u onos:rocks > /dev/null
    echo "  ✅ $app"
done

echo "[3/4] Enregistrement du CSR..."
sleep 5
curl -s -X POST \
    http://localhost:8181/onos/v1/network/configuration \
    -H "Content-Type: application/json" \
    -u onos:rocks \
    -d '{
        "devices": {
            "netconf:192.168.100.10:830": {
                "netconf": {
                    "ip": "192.168.100.10",
                    "port": 830,
                    "username": "admin",
                    "password": "cisco123",
                    "connect-timeout": 30,
                    "reply-timeout": 60,
                    "idle-timeout": 300
                },
                "basic": {
                    "driver": "netconf",
                    "type": "ROUTER",
                    "manufacturer": "Cisco",
                    "hwVersion": "CSR1000V",
                    "swVersion": "IOS-XE"
                }
            }
        }
    }' > /dev/null

echo "[4/4] Démarrage sync des ports..."
sleep 5
nohup python3 ~/netguard/netguard_autodeploy.py > ~/netguard/netguard_autodeploy.log 2>&1 &
echo "  PID: $!"

sleep 10
DEVICES=$(curl -s -u onos:rocks http://localhost:8181/onos/v1/devices \
    | python3 -c "import sys,json; print(len(json.load(sys.stdin)['devices']))")
echo ""
echo "========================================"
echo "  ✅ NetGuard prêt — $DEVICES device(s)"
echo "  Logs: tail -f ~/netguard/netguard_autodeploy.log"
echo "========================================"
