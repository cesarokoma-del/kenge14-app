import { useEffect, useState } from 'react'
import Head from 'next/head'

const CLE = 'kenge14-guide-icone-masque'

// Explique comment ajouter l'espace locataire a l'ecran d'accueil.
// Pas de manifest : l'icone doit garder l'adresse personnelle du locataire.
export default function GuideIcone() {
  const [appareil, setAppareil] = useState(null)

  useEffect(() => {
    let masque = false
    try { masque = localStorage.getItem(CLE) === '1' } catch (e) { /* stockage indisponible */ }
    const dejaInstalle = window.navigator.standalone === true ||
      window.matchMedia('(display-mode: standalone)').matches
    if (masque || dejaInstalle) return
    setAppareil(/iPhone|iPad|iPod/i.test(window.navigator.userAgent) ? 'iphone' : 'android')
  }, [])

  function masquer() {
    try { localStorage.setItem(CLE, '1') } catch (e) { /* stockage indisponible */ }
    setAppareil(null)
  }

  return (
    <>
      <Head>
        <title>KENGE 14</title>
        <link rel="icon" type="image/png" href="/icone-kenge14.png" />
        <link rel="apple-touch-icon" href="/icone-kenge14.png" />
        <meta name="apple-mobile-web-app-title" content="KENGE 14" />
        <meta name="theme-color" content="#059669" />
        <meta name="robots" content="noindex" />
        <meta name="referrer" content="no-referrer" />
      </Head>

      {appareil && (
        <div className="bg-emerald-50 rounded-xl p-5 border border-emerald-200">
          <div className="flex items-center gap-3 mb-3">
            <img src="/icone-kenge14.png" alt="" className="w-12 h-12 rounded-xl" />
            <h3 className="font-bold text-gray-800">Gardez cette page sur votre téléphone</h3>
          </div>
          {appareil === 'iphone' ? (
            <ol className="list-decimal pl-5 space-y-1 text-sm text-gray-700">
              <li>Ouvrez cette page dans <strong>Safari</strong>.</li>
              <li>Touchez <strong>Partager</strong> (le carré avec une flèche vers le haut).</li>
              <li>Choisissez <strong>Sur l&apos;écran d&apos;accueil</strong>, puis <strong>Ajouter</strong>.</li>
            </ol>
          ) : (
            <ol className="list-decimal pl-5 space-y-1 text-sm text-gray-700">
              <li>Ouvrez cette page dans <strong>Chrome</strong>.</li>
              <li>Touchez les <strong>trois points</strong> en haut à droite.</li>
              <li>Choisissez <strong>Ajouter à l&apos;écran d&apos;accueil</strong>, puis confirmez.</li>
            </ol>
          )}
          <p className="text-sm text-gray-700 mt-3">
            Ensuite, touchez l&apos;icône KENGE 14 pour voir vos paiements, sans chercher le lien.
          </p>
          <button onClick={masquer} className="mt-3 text-sm text-emerald-700 font-semibold underline py-2">
            C&apos;est fait, masquer
          </button>
        </div>
      )}
    </>
  )
}
