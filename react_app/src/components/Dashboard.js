// src/components/Dashboard.js
import React, { useState, useEffect } from 'react';
import { auth, db } from '../firebase'; // Assurez-vous que le chemin est correct
import { onAuthStateChanged } from 'firebase/auth';
import { doc, getDoc } from 'firebase/firestore';

const Dashboard = () => {
  // États pour gérer les données utilisateur, le chargement et les erreurs
  const [userData, setUserData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    // onAuthStateChanged retourne une fonction pour se désabonner
    const unsubscribe = onAuthStateChanged(auth, async (user) => {
      if (user) {
        // 1. L'utilisateur est connecté, on récupère ses données Firestore
        setError(null); // Réinitialiser les erreurs précédentes
        const userDocRef = doc(db, 'utilisateurs', user.uid);
        
        try {
          const docSnap = await getDoc(userDocRef);

          if (docSnap.exists()) {
            // 2. Le document existe, on stocke les données dans l'état
            setUserData({ uid: user.uid, email: user.email, ...docSnap.data() });
          } else {
            // 3. Le document n'existe pas dans Firestore
            console.error("Aucun document utilisateur trouvé dans Firestore !");
            setError("Impossible de trouver les données utilisateur associées à ce compte.");
          }
        } catch (err) {
          console.error("Erreur lors de la récupération des données Firestore:", err);
          setError("Une erreur est survenue lors du chargement des données.");
        }

      } else {
        // 4. L'utilisateur n'est pas connecté
        setError("Utilisateur non connecté. Veuillez vous connecter pour accéder au tableau de bord.");
        setUserData(null);
      }
      
      // Dans tous les cas, le chargement est terminé
      setLoading(false);
    });

    // Nettoyage : se désabonner de l'observateur lors du démontage du composant
    return () => unsubscribe();
  }, []); // Le tableau vide assure que l'effet ne s'exécute qu'une seule fois

  // --- Rendu du composant ---

  if (loading) {
    return (
      <div style={{ padding: '20px' }}>
        <h2>Chargement...</h2>
        <p>Vérification de l'authentification et chargement des données.</p>
      </div>
    );
  }

  if (error) {
    return (
      <div style={{ padding: '20px', color: 'red' }}>
        <h2>Erreur</h2>
        <p>{error}</p>
      </div>
    );
  }

  if (userData) {
    return (
      <div style={{ padding: '20px' }}>
        <h1>Bienvenue, {userData.nom || userData.email} !</h1>
        <p>Voici vos informations :</p>
        <ul>
          <li><strong>UID :</strong> {userData.uid}</li>
          <li><strong>Email :</strong> {userData.email}</li>
          <li><strong>Nom :</strong> {userData.nom || 'Non renseigné'}</li>
          <li><strong>Prénom :</strong> {userData.prenom || 'Non renseigné'}</li>
          <li><strong>Rôle :</strong> {userData.typeUtilisateur || 'Non défini'}</li>
          {/* Ajoutez d'autres champs que vous avez dans votre collection 'utilisateurs' */}
        </ul>
      </div>
    );
  }

  // Fallback si l'utilisateur n'est pas connecté (géré par l'état d'erreur mais par sécurité)
  return (
    <div style={{ padding: '20px' }}>
      <h2>Veuillez vous connecter</h2>
    </div>
  );
};

export default Dashboard;
