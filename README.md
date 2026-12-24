# SGD — Application Web

Application web mobile **SGD** (thème bleu nuit et blanc) avec :

- Inscription bloquée sans **code d'invitation valide** (`SGD2026`, `VIP100`, `DEMO01`)
- Connexion & compte démo rapide (`+228 90000000` / `123456`)
- Tableau de bord, solde, statistiques et jauge de score de crédit
- Commandes quotidiennes (quotas et gains en XOF)
- Dépôts, retraits, historique des fonds et niveaux membres (*Temporaire, V1, V2, V3*)
- Guide d'installation mobile (écran d'accueil)

## Déploiement (Deployxa / Vercel / Netlify)

1. Connectez ce dépôt GitHub (`sgd-app`) à **Deployxa** (ou Vercel / Netlify).
2. Type de projet : **Static site** (aucune commande de build requise, dossier racine `/`, fichier `index.html`).
3. Dans les paramètres DNS de votre domaine `sgd.work.gd` (sur **freedomain.one**), ajoutez les enregistrements `A` / `CNAME` fournis par votre hébergeur.
