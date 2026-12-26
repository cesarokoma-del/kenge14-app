// Le telephone du locataire se souvient de son lien (adresse courte /locataire)
const CLE = 'kenge14-espace-locataire'

export function memoriserEspace(token) {
  try { localStorage.setItem(CLE, token) } catch (e) { /* stockage indisponible */ }
}

export function lireEspaceMemorise() {
  try { return localStorage.getItem(CLE) } catch (e) { return null }
}
