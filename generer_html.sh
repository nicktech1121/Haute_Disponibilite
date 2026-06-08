#!/bin/bash

# Config MySQL
DB_USER="admin"
DB_PASS="admin1234"  # Mets ton mot de passe si t'en as un
DB_NAME="Produits"
TABLE="Produit"
FICHIER_HTML="/tmp/produits.html"  # <- Changé ici

# Tableaux pour générer du random
NOMS=("Clavier" "Souris" "Ecran" "PC" "Cable" "Casque" "Webcam" "Hub" "SSD" "RAM")
PRIX_MIN=5
PRIX_MAX=500

# 1. Génère nom et prix aléatoire
NOM_RANDOM=${NOMS[$RANDOM % ${#NOMS[@]}]}
PRIX_RANDOM=$(echo "scale=2; $PRIX_MIN + $RANDOM/32767 * ($PRIX_MAX - $PRIX_MIN)" | bc)

# 2. Insertion dans MySQL
mysql -u $DB_USER -p$DB_PASS -D $DB_NAME  -e "INSERT INTO $TABLE (nom, prix) VALUES ('$NOM_RANDOM', $PRIX_RANDOM);"

if [ $? -ne 0 ]; then
    echo "Erreur lors de l'insertion"
    exit 1
fi
echo "Ajouté: $NOM_RANDOM - $PRIX_RANDOM €"

# 3. Génère le fichier HTML
echo "Génération du HTML dans $FICHIER_HTML..."

cat > "$FICHIER_HTML" <<EOF
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Liste des Produits</title>
    <meta http-equiv="refresh" content="5">
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; }
        table { border-collapse: collapse; width: 600px; }
        th, td { border: 1px solid #ddd; padding: 12px; text-align: left; }
        th { background-color: #4CAF50; color: white; }
        tr:nth-child(even){background-color: #f2f2f2;}
        h1 { color: #333; }
        .date { color: #666; font-size: 14px; }
    </style>
</head>
<body>
    <h1>Liste des Produits</h1>
    <p class="date">Généré le: $(date '+%d/%m/%Y à %H:%M:%S')</p>
    <table>
        <tr>
            <th>ID</th>
            <th>Nom</th>
            <th>Prix €</th>
        </tr>
EOF

# 4. Ajoute chaque ligne de la base dans le HTML
mysql -u $DB_USER -p$DB_PASS -D $DB_NAME -N -e "SELECT id, nom, prix FROM $TABLE ORDER BY id DESC;" | while read id nom prix; do
    echo "        <tr><td>$id</td><td>$nom</td><td>$prix</td></tr>" >> "$FICHIER_HTML"
done

# 5. Ferme le HTML
cat >> "$FICHIER_HTML" <<EOF
    </table>
</body>
</html>
EOF

echo "HTML généré: $FICHIER_HTML"
echo "Ouvre avec: firefox $FICHIER_HTML"
