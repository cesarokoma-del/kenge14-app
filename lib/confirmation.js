// Confirmation des paiements par le locataire (Bloc N-2)
// Avant cette date, les paiements restent signes dans les cahiers
export const DEBUT_CONFIRMATION = '2026-12-01'

export function confirmationAttendue(p) {
  return p.statut === 'recu' && !p.confirme_le && (p.date_paiement || '') >= DEBUT_CONFIRMATION
}

export function dateConfirmation(p) {
  return new Date(p.confirme_le).toLocaleDateString('fr-FR', { day: 'numeric', month: 'long', year: 'numeric' })
}
