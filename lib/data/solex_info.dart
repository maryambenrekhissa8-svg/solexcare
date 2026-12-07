/// Coordonnées de l'entreprise Solex (écran Profil / Contact).
class SolexInfo {
  static const String nom = 'Solex PV';
  static const String telephone = '+21674000000'; // À REMPLACER
  static const String whatsapp = '21620000000'; // À REMPLACER (indicatif + numéro, sans + ni espaces)
  static const String email = 'contact@solex.tn'; // À REMPLACER
  static const String adresse = 'Sfax, Tunisie'; // À REMPLACER
  static const double latitude = 34.7406; // À REMPLACER
  static const double longitude = 10.7603; // À REMPLACER

  /// Site web ou page Facebook de Solex (ouvert via le sélecteur « Ouvrir avec »).
  static const String siteWeb = 'https://www.google.com/search?q=Solex+PV+Sfax'; // À REMPLACER

  /// Tarif utilisé pour estimer les économies (DT / kWh).
  static const double tarifKwh = 0.250; // À AJUSTER selon le tarif STEG

  /// Émissions de CO₂ évitées par kWh solaire produit (kg).
  static const double facteurCo2 = 0.5; // valeur indicative
}
