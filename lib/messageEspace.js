// Message WhatsApp qui donne au locataire le lien de son espace
const SITE = 'https://kenge14-app.vercel.app'

export function lienWhatsAppEspace(loc) {
  const numero = loc.telephone.replace(/[^0-9]/g, '').replace(/^00/, '').replace(/^0/, '243')
  const message = [
    'Bonjour ' + loc.noms_complet + ',',
    'Voici votre espace personnel KENGE 14 :',
    SITE + '/locataire/' + loc.acces_token,
    'Vous pouvez y voir vos paiements, télécharger vos reçus et confirmer chaque paiement. Votre confirmation remplace la signature du cahier.',
    "Ouvrez le lien, puis suivez les indications pour garder l'icône KENGE 14 sur votre téléphone.",
    'Ce lien est personnel, ne le partagez pas.',
    'Cesar, KENGE 14'
  ].join('\n\n')
  return 'https://wa.me/' + numero + '?text=' + encodeURIComponent(message)
}
