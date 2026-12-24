<p align="center">
  <a href="../problematique-et-choix.md"><img src="https://img.shields.io/badge/FR-Français-002654?style=for-the-badge" alt="Français" /></a>
  &nbsp;
  <a href="why-this-stack.md"><img src="https://img.shields.io/badge/EN-English-C8102E?style=for-the-badge" alt="English" /></a>
</p>

# Problem statement and tool choice

## 1. The problem (generic)

Any organization running field surveys hits the same constraints:

| Need | Implication |
|------|-------------|
| Interviewers on phones, often **offline** | Android app + sync when the server is available |
| **Complex** questionnaires (rosters, validations, sections) | Authoring + testing tools (Designer / WebTester) |
| **Team** structure: supervisors / interviewers / HQ | Roles, assignments, status tracking |
| Potentially sensitive data / media | Controlled hosting, backups, HTTPS before real data |
| Tight budget | Low-cost VM, sync windows (24/7 not required) |
| Little DevOps in the field | Local Designer; server = HQ only |

**Decision:** do not write a collection app from scratch — **industrialize** a mature open-source platform (Docker, cloud, backups, ops) so the organization **owns** its collection chain.

Pilot deployments (e.g. contract monitoring, agronomic trials) are **validation cases**, not the exclusive scope of the kit.

---

## 2. Why Survey Solutions (World Bank)?

[Survey Solutions](https://docs.mysurvey.solutions/) is the World Bank’s open-source platform for large-scale CAPI/CAWI.

It matches the operational model we want:

1. **Clear business chain** — Designer → Headquarters → Android Interviewer.  
2. **Field governance** — roles, assignments, statuses.  
3. **Rich questionnaires** — rosters, validations, multimedia.  
4. **Offline sync** — work without Internet; sync when HQ is up.  
5. **Self-hosting** — active data on **your** VM; object storage = encrypted backup, not the business SaaS.

This repo shows the **engineering** to run it autonomously: slim Docker image, Compose, Designer tunnel, field accounts, *age* backups, HTTPS-ready edge.

---

## 3. Why not KoBoToolbox alone?

[KoBoToolbox](https://www.kobotoolbox.org/) / ODK is excellent for fast XLSForm surveys (often cloud-hosted).

| Criterion | KoBo / ODK | Survey Solutions (self-hosted) |
|-----------|------------|--------------------------------|
| Quick form | ★★★★★ | ★★★★ |
| Campaign ops (assignments, teams) | ★★★ | ★★★★★ |
| HQ server sovereignty | Variable (often cloud) | ★★★★★ if self-hosted |
| Offline Android | ★★★★★ | ★★★★★ |
| DevOps industrialization | Not the main focus | Core of this repo |

KoBo remains relevant for light, one-off collections. For a **structured M&E setup** under the organization’s control, Survey Solutions + this deployment kit is the retained choice.

---

## 4. What “autonomy” means here

- You are not required to use the cloud Designer at `designer.mysurvey.solutions` to produce questionnaires.  
- Your HQ does not send business data to a third-party SaaS.  
- Another developer can take this repo and **reproduce** the same stack for their client / employer — see [reproduce.md](reproduce.md).

← [English README](../../README.en.md) · [Français](../problematique-et-choix.md)
