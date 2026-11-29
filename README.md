# Guinée Eco : préversion du site

Préversion statique présentée au client (mise en page de quotidien économique, identité Guinée Eco).
Déployée sur Hostinger. Site réalisé par [ConforDev](https://confordev.com).

- `index.html` : toutes les pages du prototype, par ancres (#article-1, #mines, #recherche, #marches, #direct,
  #journal, #connexion, #abonnement, #publicite, #contact, #newsletters, #podcasts, #videos, #dossiers,
  #mentions-legales, #confidentialite, #cookies, #charte, #plan-du-site, #en-continu, #mes-articles)
- Liens des réseaux sociaux et des boutons App Store / Google Play : objets `SOCIAL` et `STORES` en haut du script
- Emplacements publicitaires : blocs `.ad` avec bannières de démonstration (fonction `ad()` et objet `CR` du script), à remplacer par AdSense ou par les annonces
- Kit média : `kit-media-guinee-eco.pdf`, consultable et téléchargeable sur la page #publicite
- Bandeau cookies : le choix est dans `window.geConsent` (charger GA/AdSense seulement si « accept »)
- Sur WordPress, chaque page et article deviendra une vraie URL (/AAAA/MM/JJ/slug/) avec sitemap complet
- Emplacements Google Analytics / AdSense : commentaires dans `<head>` de `index.html`
- `ads.txt` : à compléter avec la ligne AdSense
- `robots.txt` et `<meta name="robots">` : bloquent l'indexation tant que c'est une préversion
