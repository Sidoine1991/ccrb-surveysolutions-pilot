# Problématique CCR-B et choix d’outil

## 1. Le problème métier

Le **CCR-B** (Conseil de Concertation des Riziculteurs du Bénin) a besoin d’une **plateforme de collecte de données de terrain** pour le suivi-évaluation (contrats FIPA, plantations, enquêtes périodiques, etc.).

Contraintes observées :

| Besoin | Implication |
|--------|-------------|
| Enquêteurs sur téléphone, souvent **hors ligne** | App Android + sync quand le serveur est disponible |
| Questionnaires **complexes** (rosters, validations, sections) | Outil de conception + tests (Designer / WebTester) |
| **Multilingue** (FR + langues nationales : yoruba, fon, adja, nago…) et parfois **audio** | Support linguistique et médias |
| Organisation **équipe** : superviseurs / enquêteurs / HQ | Rôles, assignments, suivi des statuts |
| Volumes potentiellement élevés + données sensibles / médias | Hébergement maîtrisé, sauvegardes, HTTPS avant données réelles |
| Budget très serré (~ordre **2 USD/mois** souhaité) | VM bas coût, fenêtres de sync (pas 24/7 obligatoire) |
| Compétences S&E sur PC, pas d’équipe DevOps dédiée sur le terrain | Designer local ; serveur = HQ seulement |

**Décision stratégique :** ne pas écrire une app de collecte *from scratch*, mais **adapter une solution open source mature** et l’industrialiser (Docker, cloud, backups, ops).

---

## 2. Pourquoi Survey Solutions (Banque mondiale) ?

[Survey Solutions](https://docs.mysurvey.solutions/) est la plateforme open source de la **Banque mondiale** pour la collecte CAPI/CAWI à grande échelle.

Pour le CCR-B, elle colle bien au modèle opérationnel :

1. **Chaîne métier claire**  
   Designer (conception) → Headquarters (pilote, assignments, export) → Interviewer Android (terrain).

2. **Gouvernance de terrain**  
   Rôles Admin / HQ / Supervisor / Interviewer, assignments nominatifs, rapports « Surveys and Statuses », équipes — adapté à un dispositif S&E structuré (pas seulement un formulaire ponctuel).

3. **Questionnaires riches**  
   Rosters, validations, multimédia ; Designer + WebTester pour itérer avant la campagne.

4. **Sync offline**  
   Les enquêteurs travaillent sans Internet ; ils synchronisent quand la VM HQ est allumée (fenêtres planifiées acceptées).

5. **Souveraineté / auto-hébergement**  
   HQ + PostgreSQL sur **notre** VM GCP ; les données actives ne sont pas « lock-in » sur un SaaS tiers. R2 = **sauvegarde chiffrée**, pas le stockage actif.

6. **Alignement institutionnel**  
   Stack déjà utilisée / documentée dans l’écosystème développement & statistiques ; documentation publique solide.

Ce dépôt montre l’**ingénierie** pour la faire tourner en pilote : image Docker mince, compose, tunnel Designer, comptes terrain, backups *age* → R2, HTTPS prêt.

---

## 3. Pourquoi pas KoBoToolbox (seul) ?

[KoBoToolbox](https://www.kobotoolbox.org/) (XLSForm / ODK) est un excellent outil — largement utilisé en humanitaire et en ONG. Il n’a **pas** été écarté parce qu’il serait « mauvais », mais parce qu’il répond à un **autre profil de besoin**.

| Critère | KoBoToolbox / ODK | Survey Solutions (choix CCR-B) |
|---------|-------------------|--------------------------------|
| Mise en route rapide (formulaire XLSForm, cloud KoBo) | Très fort | Plus lourd à déployer |
| Formulaires simples → moyens | Excellent | Excellent aussi |
| **Case management** (assignments, équipes superviseur → enquêteur, suivi de campagne) | Limité / à compléter | **Natif et central** |
| Rôles terrain structurés (HQ / Superviseur / Enquêteur) | Partiel | **Modèle de référence** |
| Designer + tests intégrés (WebTester) | Form builders XLSForm | Designer + WebTester dédiés |
| Auto-hébergement maîtrisé (HQ + PG + backups chiffrés) | Possible (KPI/KoBo) mais autre stack | Cible de ce pilote |
| Offline Android | Fort (Collect / KoBo Collect) | Fort (Interviewer) |
| Coût / simplicité cloud | Très attractif (kf.kobotoolbox.org) | Auto-hébergé low-cost GCP |

**En résumé :**

- **KoBo** = aller vite sur des formulaires ODK, souvent cloud, idéal humanitaire / enquêtes légères.  
- **Survey Solutions** = piloter une **campagne structurée** avec hiérarchie d’équipes, assignments et exports HQ — mieux aligné avec le S&E CCR-B (FIPA, suivi de contrats, contrôles de réalisation).

Rien n’empêche d’utiliser KoBo **en complément** pour des collectes ponctuelles ultra-simples ; le **socle S&E principal** retenu pour ce projet est Survey Solutions.

---

## 4. Alternatives rapidement considérées

| Option | Pourquoi non (pour ce pilote) |
|--------|-------------------------------|
| App mobile custom | Coût / délai / maintenance trop élevés |
| Google Forms / Excel | Pas offline robuste, pas d’équipes terrain, faible gouvernance |
| ODK Aggregate seul | Moins de couche « campagne / assignments » que SS |
| SaaS KoBo uniquement | Moins de contrôle data residency / ops ; modèle d’équipe moins riche |

---

## 5. English summary

**Problem:** CCR-B needs structured field data collection (complex questionnaires, offline Android, supervisor teams, multilingual/media, tight budget).

**Choice:** Self-host **World Bank Survey Solutions** (Designer → HQ → Interviewer) rather than build from scratch.

**Why not KoBoToolbox alone?** KoBo/ODK excels at fast XLSForm surveys and cloud setups; Survey Solutions better matches **assignment-based case management**, HQ/supervisor/interviewer roles, and a controlled self-hosted S&E pipeline. KoBo remains valid for lighter one-off forms.
