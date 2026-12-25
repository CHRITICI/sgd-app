# Règles de Workflow — Projet SGD (`CHRITICI/sgd-app`)

Ce projet suit un workflow strict en **3 phases**. Chaque tâche doit respecter l'ordre et les outils associés à sa phase.

---

## 1. PHASE ARCHITECTURE & PLAN
- **Quand l'utiliser :** Uniquement lorsqu'une nouvelle fonctionnalité complexe, une évolution d'architecture ou un refactoring important est demandé.
- **Règle :** Activer les skills d'ingénierie et de planification disponibles dans `.agents/skills/` (ou dans l'environnement) pour concevoir le plan technique avant toute modification de code.
- **Pour les petites corrections ou ajustements simples :** Passer directement à la phase concernée sans sur-planifier.

## 2. PHASE DESIGN & UI
- **Quand l'utiliser :** Pour tout ce qui touche à l'interface utilisateur, au CSS, à la typographie, aux icônes, aux animations et à la mise en page.
- **Règle :** Utiliser exclusivement les skills UI/UX dédiés (comme `ui-ux-pro-max`, `impeccable`, ou les skills de design actifs tels que `redesign-screen` / `web-app-development`) pour concevoir et valider le rendu visuel.
- **Contraintes SGD :** Conserver la lisibilité mobile-first, les libellés clairs en français et la cohérence avec la charte bleu nuit (`#0B192C`) & or de SGD.

## 3. PHASE CODE & MODIFICATION
- **Quand l'utiliser :** Lors de toute écriture ou modification de fichier (`index.html`, `sw.js`, `supabase.sql`, etc.).
- **Règle :** Appliquer systématiquement une approche minimaliste et chirurgicale (type `andrej-karpathy-skills`) :
  - Modifier uniquement les fichiers et les lignes strictement nécessaires à la demande.
  - Ne jamais casser ni réécrire l'existant qui fonctionne déjà (logique métier, authentification Supabase, mots de passe en clair dans `clients`, PWA).
  - Vérifier la syntaxe et le bon fonctionnement après chaque modification.
