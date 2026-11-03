/// Texts of the legal notice and the terms of use, published by CroustyLab.
///
/// Items marked `[À compléter]` are mandatory details (French LCEN art. 6)
/// that must be filled in by the publisher before release.
class LegalDocument {
  final String title;
  final String updatedAt;
  final List<(String, String)> sections;

  const LegalDocument({
    required this.title,
    required this.updatedAt,
    required this.sections,
  });
}

const kPublisherName = 'CroustyLab';
const kPublisherWebsite = 'croustylab.org';
const kPublisherEmail = 'contact@croustylab.org';

const legalNotice = LegalDocument(
  title: 'Mentions légales',
  updatedAt: '9 octobre 2026',
  sections: [
    (
      'Éditeur',
      "L'application Verger est éditée par $kPublisherName.\n"
          'Site : $kPublisherWebsite\n'
          'Contact : $kPublisherEmail\n',
    ),
    (
      'Hébergement',
      "Verger fonctionne hors ligne : les données saisies (vergers, arbres, "
          "fiches, notes, compte) sont enregistrées uniquement sur l'appareil "
          "de l'utilisateur et ne sont hébergées sur un serveur privée en France.\n",
    ),
    (
      'Données personnelles',
      "Les seules données personnelles traitées sont le nom d'utilisateur, "
          "l'adresse e-mail et le mot de passe, ce dernier étant stocké sous "
          'forme chiffrée (empreinte salée). Ces données restent sur '
          "l'appareil et ne sont transmises à aucun tiers.\n"
          "Conformément au RGPD, vous disposez d'un droit d'accès, de "
          "rectification et d'effacement. La suppression de l'application "
          'efface toutes les données. Pour toute question : $kPublisherEmail.',
    ),
    (
      'Propriété intellectuelle',
      "L'application, son nom, son identité visuelle et ses contenus sont la "
          'propriété de $kPublisherName. Toute reproduction sans autorisation '
          'est interdite. Les photos importées par les utilisateurs restent '
          'leur propriété.',
    ),
  ],
);

const termsOfUse = LegalDocument(
  title: "Conditions générales d'utilisation",
  updatedAt: '9 octobre 2026',
  sections: [
    (
      '1. Objet',
      "Les présentes conditions générales d'utilisation (CGU) encadrent "
          "l'utilisation de l'application Verger, éditée par $kPublisherName "
          '($kPublisherWebsite), qui permet de recenser ses vergers, rangées, '
          'arbres, fiches fruits et notes.',
    ),
    (
      '2. Acceptation',
      "La création d'un compte vaut acceptation pleine et entière des "
          "présentes CGU. Si vous ne les acceptez pas, n'utilisez pas "
          "l'application.",
    ),
    (
      '3. Compte utilisateur',
      "Le compte est créé localement sur l'appareil avec un nom d'utilisateur, "
          'une adresse e-mail et un mot de passe. Vous êtes responsable de la '
          'confidentialité de votre mot de passe et des accès à votre appareil.',
    ),
    (
      '4. Fonctionnement hors ligne',
      "Verger fonctionne sans connexion internet. Les données sont stockées "
          "uniquement sur l'appareil : leur perte (désinstallation, panne, "
          "changement de téléphone) n'engage pas la responsabilité de "
          '$kPublisherName. Une synchronisation pourra être proposée '
          'ultérieurement ; les présentes CGU seront alors mises à jour.',
    ),
    (
      '5. Contenus de l’utilisateur',
      "Vous restez propriétaire des contenus que vous saisissez (textes, "
          'photos, plans). Vous garantissez disposer des droits sur les images '
          'importées.',
    ),
    (
      '6. Responsabilité',
      "L'application est fournie « en l'état ». Les informations saisies "
          '(dates de floraison, de récolte, conseils) relèvent de la seule '
          "responsabilité de l'utilisateur. $kPublisherName ne saurait être "
          "tenu responsable d'un dommage lié à leur utilisation.",
    ),
    (
      '7. Évolution des CGU',
      '$kPublisherName peut modifier les présentes CGU à tout moment. La '
          'version en vigueur est consultable dans les réglages de '
          "l'application.",
    ),
  ],
);
