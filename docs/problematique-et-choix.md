<p align="center">
  <a href="problematique-et-choix.md"><img src="https://img.shields.io/badge/FR-Français-002654?style=for-the-badge" alt="Français" /></a>
  &nbsp;
  <a href="en/why-this-stack.md"><img src="https://img.shields.io/badge/EN-English-C8102E?style=for-the-badge" alt="English" /></a>
</p>

# Problématique et choix d’outil

## 1. Le problème (générique)

Toute organisation qui mène des enquêtes de terrain se heurte aux mêmes contraintes :

| Besoin | Implication |
|--------|-------------|
| Enquêteurs sur téléphone, souvent **hors ligne** | App Android + sync quand le serveur est disponible |
| Questionnaires **complexes** (rosters, validations, sections) | Outil de conception + tests (Designer / WebTester) |
| Organisation **équipe** : superviseurs / enquêteurs / HQ | Rôles, assignments, suivi des statuts |
| Données éventuellement sensibles / médias | Hébergement maîtrisé, sauvegardes, HTTPS avant données réelles |
| Budget serré | VM bas coût, fenêtres de sync (pas 24/7 obligatoire) |
| Peu de DevOps sur le terrain | Designer local ; serveur = HQ seulement |

**Décision :** ne pas écrire une app from scratch — **industrialiser** une plateforme open source mature (Docker, cloud, backups, ops) pour que l’organisation **possède** sa chaîne de collecte.

Les déploiements pilotes (ex. suivi de contrats agricoles, essais agronomiques) servent de **cas de validation**, pas de périmètre exclusif du kit.

---

## 2. Pourquoi Survey Solutions (Banque mondiale) ?

[Survey Solutions](https://docs.mysurvey.solutions/) est la plateforme open source de la **Banque mondiale** pour la collecte CAPI/CAWI à grande échelle.

Elle colle au modèle opérationnel recherché :

1. **Chaîne métier claire** — Designer → Headquarters → Interviewer Android.  
2. **Gouvernance de terrain** — rôles, assignments, statuts.  
3. **Questionnaires riches** — rosters, validations, multimédia.  
4. **Sync offline** — travail sans Internet ; sync quand le HQ est allumé.  
5. **Auto-hébergement** — données actives sur **votre** VM ; object storage = backup chiffré, pas le SaaS métier.

Ce dépôt montre l’**ingénierie** pour la faire tourner en autonomie : image Docker mince, compose, tunnel Designer, comptes terrain, backups *age*, HTTPS prêt.

---

## 3. Pourquoi pas KoBoToolbox seul ?

[KoBoToolbox](https://www.kobotoolbox.org/) / ODK est excellent pour des formulaires XLSForm rapides (souvent cloud).

| Critère | KoBo / ODK | Survey Solutions (auto-hébergé) |
|---------|------------|----------------------------------|
| Formulaire rapide | ★★★★★ | ★★★★ |
| Pilotage campagne (assignments, équipes) | ★★★ | ★★★★★ |
| Souveraineté serveur HQ | Variable (souvent cloud) | ★★★★★ si self-host |
| Offline Android | ★★★★★ | ★★★★★ |
| Industrialisation DevOps | Moins le sujet | Cœur de ce repo |

KoBo reste pertinent pour des collectes ponctuelles légères. Pour un **dispositif S&E structuré** sous contrôle de l’organisation, Survey Solutions + ce kit de déploiement est le choix retenu.

---

## 4. Ce que « autonomie » signifie ici

- Vous n’êtes pas obligés d’utiliser le Designer cloud `designer.mysurvey.solutions` pour produire.  
- Votre HQ n’envoie pas les données métier vers un SaaS tiers.  
- Un autre développeur peut reprendre ce dépôt et **reproduire** la même stack chez son client / son employeur — voir [reproduce.md](reproduce.md).

← [README FR](../README.md) · [English](en/why-this-stack.md)
