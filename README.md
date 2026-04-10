Workflow complet à chaque session

Terminal 1 — démarrer ONOS
bashcd ~/onos
bazel run onos-local -- debug

Attendre que tu voies Started dans les logs (~60 secondes).


Terminal 2 — lancer NetGuard
bash~/netguard/netguard_start.sh
Ce script fait automatiquement dans l'ordre :

Attend que ONOS soit prêt
Active les apps NETCONF
Enregistre le CSR dans ONOS
Lance la sync automatique des ports toutes les 60s


Pour ajouter un nouveau routeur
bashnano ~/netguard/netguard_config.json
Ajouter un bloc dans routers :
json{
  "ip": "192.168.100.20",
  "port": 830,
  "ssh_port": 22,
  "username": "admin",
  "password": "cisco123",
  "hw": "CSR1000V",
  "sw": "IOS-XE"
}
Sauvegarder (Ctrl+X → Y) — le script le prend en compte automatiquement au prochain cycle.
