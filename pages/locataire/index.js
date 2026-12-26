import { useEffect, useState } from 'react'
import { useRouter } from 'next/router'
import { lireEspaceMemorise } from '../../lib/espaceMemorise'

// Adresse courte : rouvre l'espace deja visite sur ce telephone
export default function EntreeLocataire() {
  const router = useRouter()
  const [inconnu, setInconnu] = useState(false)

  useEffect(() => {
    const token = lireEspaceMemorise()
    if (token) router.replace('/locataire/' + encodeURIComponent(token))
    else setInconnu(true)
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [])

  return (
    <div className="min-h-screen bg-gray-50 flex items-center justify-center p-4">
      {inconnu ? (
        <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6 max-w-sm text-center">
          <h1 className="text-xl font-bold text-gray-800 mb-2">KENGE 14</h1>
          <p className="text-gray-600">
            Ce téléphone ne connaît pas encore votre espace. Ouvrez une première fois le lien reçu
            par WhatsApp, ou demandez-le à votre bailleur.
          </p>
        </div>
      ) : (
        <div className="text-emerald-600 text-xl">Chargement...</div>
      )}
    </div>
  )
}
