#!/bin/bash

# Adresses IP (à adapter à ton réseau)
PC2_IP="192.168.1.147"
PC3_IP="192.168.1.148"
PC4_IP="192.168.1.144"
PC2_USER="danielle"

REMOTE_FILE="/tmp/produits.html"
LOCAL_FILE="/tmp/produits.html"
DEST_DIR="/var/www/html/produits.html"
scp ${PC2_USER}@${PC2_IP}:${REMOTE_FILE} ${LOCAL_FILE}
scp ${LOCAL_FILE} saint@${PC3_IP}:${DEST_DIR}
scp ${LOCAL_FILE} unknown@${PC4_IP}:${DEST_DIR}
echo "Transfert terminé vers PC3 et PC4"
