/// Mise en forme des dates et des nombres en français.
class Fmt {
  static const List<String> _moisCourts = [
    'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
    'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.',
  ];
  static const List<String> _moisLongs = [
    'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
    'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
  ];
  static const List<String> _joursCourts = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
  static const List<String> _joursLongs = [
    'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche',
  ];

  /// 7 déc. 2026
  static String date(DateTime d) => '${d.day} ${_moisCourts[d.month - 1]} ${d.year}';

  /// Lundi 7 décembre
  static String dateLongue(DateTime d) =>
      '${_joursLongs[d.weekday - 1]} ${d.day} ${_moisLongs[d.month - 1]}';

  /// mars 2024
  static String moisAnnee(DateTime d) => '${_moisLongs[d.month - 1]} ${d.year}';

  /// Lun
  static String jourCourt(DateTime d) => _joursCourts[d.weekday - 1];

  /// 07/12
  static String jourMois(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';

  /// 12,5 (virgule décimale à la française)
  static String nombre(double valeur, {int decimales = 1}) =>
      valeur.toStringAsFixed(decimales).replaceAll('.', ',');

  static String kwh(double valeur) => '${nombre(valeur)} kWh';

  /// Le dinar tunisien s'affiche avec 3 décimales (millimes).
  static String dinars(double valeur) => '${nombre(valeur, decimales: 3)} DT';

  static String salutation(DateTime maintenant) {
    if (maintenant.hour < 12) return 'Bonjour';
    if (maintenant.hour < 18) return 'Bon après-midi';
    return 'Bonsoir';
  }
}
