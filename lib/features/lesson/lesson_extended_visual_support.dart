import 'package:flutter/material.dart';

import '../../data/models/models.dart';

/// Deuxième bibliothèque de supports visuels : sciences, environnement,
/// technologie et géographie. Les supports sont dessinés avec Flutter et
/// fonctionnent sans connexion ni images distantes.
class ExtendedLessonVisualSupport extends StatelessWidget {
  final Lesson lesson;
  const ExtendedLessonVisualSupport({super.key, required this.lesson});

  _Support? get _support {
    final text = lesson.title.toLowerCase();
    if (RegExp(r'groupes égaux|multiplication par addition répétée').hasMatch(text)) {
      return const _Support(
        title: 'La multiplication représentée par des groupes égaux',
        showArrows: false,
        icon: Icons.calculate,
        nodes: ['4 groupes de 3', '3 + 3 + 3 + 3', '4 × 3 = 12'],
        explanation: 'Quatre groupes de trois objets donnent 3 + 3 + 3 + 3 = 12, soit 4 × 3 = 12. La multiplication permet de compter plus rapidement des groupes égaux.',
        activity: 'Former des groupes et vérifier une multiplication',
        materials: '12 petits cailloux propres ou bouchons, une feuille et un crayon.',
        steps: ['Pose 12 objets sur la table.', 'Répartis-les en 4 groupes contenant le même nombre.', 'Compte les objets dans un groupe.', 'Écris l’addition répétée puis la multiplication correspondante.', 'Recommence avec 3 groupes de 4 objets.'],
        result: '4 groupes de 3 et 3 groupes de 4 contiennent chacun 12 objets.',
        safety: 'Utilise des objets assez gros pour ne pas être avalés et range-les après l’activité.'
      );
    }
    if (RegExp(r'aimants? et magnétisme|magnétisme|pôles d.un aimant|aimant permanent').hasMatch(text)) {
      return const _Support(
        title: 'Le magnétisme : deux pôles',
        visual: _SupportVisual.magnet,
        showArrows: false,
        icon: Icons.explore,
        nodes: ['Pôle nord', 'Aimant', 'Pôle sud'],
        explanation: 'Un aimant possède deux pôles. Deux pôles opposés s’attirent ; deux pôles identiques se repoussent.',
        activity: 'Observer l’attraction et la répulsion des pôles',
        materials: 'Deux aimants dont les pôles nord et sud sont repérés.',
        steps: ['Choisis un pôle de chaque aimant.', 'Approche doucement les deux pôles nord l’un de l’autre, sans les laisser heurter.', 'Inverse un aimant pour rapprocher un pôle nord et un pôle sud.', 'Observe et note si les aimants s’attirent ou se repoussent.'],
        result: 'Deux pôles identiques se repoussent ; deux pôles opposés s’attirent. Ne conclus pas qu’un aimant attire tous les métaux. ',
        safety: 'Ne place pas l’aimant près d’un téléphone, d’une carte magnétique ou d’un appareil médical.'
      );
    }
    if (RegExp(r'propagation du son|vibration sonore|production du son').hasMatch(text)) {
      return const _Support(
        title: 'Comment le son se propage',
        visual: _SupportVisual.sound,
        icon: Icons.graphic_eq,
        nodes: ['Source qui vibre', 'Milieu matériel', 'Oreille'],
        explanation: 'Un son est produit par une vibration. Elle se transmet dans un milieu matériel (air, eau ou solide) jusqu’à l’oreille ; le son ne se propage pas dans le vide.',
        activity: 'Observer la vibration qui produit un son',
        materials: 'Une boîte en carton vide et un élastique épais, en bon état.',
        steps: ['Place l’élastique autour de la boîte sans le tendre excessivement.', 'Avec l’accord de l’enseignant, pince doucement l’élastique et relâche-le.', 'Observe le mouvement rapide de l’élastique et écoute le son produit.', 'Pince-le doucement à différents endroits et compare les sons.'],
        result: 'L’élastique vibre lorsqu’il produit un son. La boîte peut renforcer le son en transmettant ses vibrations à l’air.',
        safety: 'N’utilise pas un élastique usé ou trop tendu. Ne le dirige pas vers le visage et ne produis pas de sons forts près des oreilles.'
      );
    }
    if (RegExp(r'chaine alimentaire|chaîne alimentaire|réseau alimentaire').hasMatch(text)) {
      return const _Support(
        title: 'Exemple de chaîne alimentaire',
        visual: _SupportVisual.foodChain,
        icon: Icons.eco,
        nodes: ['Herbe', 'Criquet', 'Grenouille', 'Serpent'],
        explanation: 'La flèche va de l’organisme mangé vers celui qui le mange : elle indique le transfert de matière et d’énergie.',
        activity: 'Construire une chaîne alimentaire locale',
        materials: 'Feuille, crayon et exemples d’êtres vivants observés dans ton environnement.',
        steps: ['Choisis une plante et trois animaux de ton milieu.', 'Identifie qui mange qui à partir d’observations ou d’un document fiable.', 'Dessine les êtres vivants dans l’ordre.', 'Trace chaque flèche de l’aliment vers le consommateur.', 'Vérifie que chaque organisme peut réellement se nourrir de celui qui le précède.'],
        result: 'Exemple possible : herbe → criquet → grenouille → serpent. La chaîne dépend du milieu et toutes les espèces ne suivent pas nécessairement cette suite.',
        safety: 'Observe les animaux à distance et ne détruis pas leur habitat.'
      );
    }
    if (RegExp(r'composition du sol|constituants du sol').hasMatch(text)) {
      return const _Support(
        title: 'Les principaux constituants du sol',
        showArrows: false,
        icon: Icons.landscape,
        nodes: ['Matières minérales', 'Matière organique', 'Eau', 'Air'],
        explanation: 'Le sol est un mélange de particules minérales, de matière organique, d’eau et d’air. Les proportions varient selon le lieu et les conditions du milieu.',
        activity: 'Observer un échantillon de sol et identifier ses constituants',
        materials: 'Un peu de terre, une coupelle, une loupe si disponible et un bocal transparent.',
        steps: ['Observe la terre sèche dans la coupelle.', 'Repère les petits fragments minéraux et les restes végétaux visibles.', 'Place une petite quantité dans le bocal et ajoute un peu d’eau avec l’aide de l’enseignant.', 'Observe les bulles d’air qui peuvent s’échapper et les particules qui se déposent.', 'Note les constituants observés et ceux qui ne sont pas visibles directement.'],
        result: 'Un sol contient des éléments solides, de l’eau et de l’air ; il abrite aussi des organismes vivants.',
        safety: 'Ne goûte pas la terre, évite la poussière et lave-toi les mains après l’activité.'
      );
    }
    if (RegExp(r'couches du sol|profil du sol|horizons du sol').hasMatch(text)) {
      return const _Support(
        title: 'Profil simplifié des horizons du sol',
        visual: _SupportVisual.soilProfile,
        showArrows: false,
        icon: Icons.landscape,
        nodes: ['Litière et humus', 'Horizon A', 'Horizon B', 'Roche mère altérée'],
        explanation: 'Un profil de sol présente des horizons superposés. Leur épaisseur et leur aspect varient selon le climat, la roche, les organismes et la durée de formation ; ce schéma est simplifié et ne décrit pas tous les sols.',
        activity: 'Lire et légender un profil de sol',
        materials: 'Un dessin de profil de sol, une feuille et un crayon.',
        steps: ['Observe les horizons représentés sur le document.', 'Repère la couche de surface riche en matière organique.', 'Repère les horizons plus profonds et la roche mère altérée.', 'Compare deux profils et note leurs différences.'],
        result: 'Les horizons sont des couches du sol qui se distinguent par leurs propriétés.',
        safety: 'Pour une observation sur le terrain, reste avec l’enseignant et ne creuse pas près d’une route ou d’un ouvrage.'
      );
    }
    if (RegExp(r'décantation d.un échantillon de sol|décantation du sol').hasMatch(text)) {
      return const _Support(
        title: 'Observer la décantation d’un échantillon de sol',
        visual: _SupportVisual.soilSample,
        icon: Icons.landscape,
        showArrows: false,
        nodes: ['Sol + eau', 'Matières flottantes', 'Particules déposées', 'Eau plus claire'],
        explanation: 'Après agitation et repos, certaines matières organiques peuvent flotter et les particules minérales se déposent à des vitesses différentes. Cette observation montre la composition d’un échantillon ; elle ne représente pas les véritables horizons d’un sol en place.',
        activity: 'Observer les constituants d’un sol par décantation',
        materials: 'Un bocal transparent avec couvercle, un peu de terre de jardin, de l’eau et une cuillère.',
        steps: ['Place une petite quantité de terre dans le bocal.', 'Ajoute de l’eau en laissant un espace libre, puis ferme le couvercle.', 'Agite doucement le bocal et pose-le sur une surface stable.', 'Laisse reposer plusieurs heures sans le déplacer.', 'Observe les matières flottantes, les dépôts au fond et l’eau au-dessus.'],
        result: 'L’échantillon peut montrer des matières organiques et des particules minérales qui se déposent. La séparation dépend de la taille et de la nature des particules.',
        safety: 'Ne goûte jamais la terre ni l’eau du bocal. Évite de respirer la poussière, lave-toi les mains et fais l’activité avec l’aide d’un adulte.'
      );
    }
    // Ce schéma montre uniquement une filtration sable-eau.
    // Il ne convient pas à la classification des mélanges homogènes
    // ni à une leçon consacrée à la décantation.
    if (RegExp(r'mélange homogène').hasMatch(text)) return null;
    if (RegExp(r'filtration').hasMatch(text)) {
      return const _Support(
        title: 'Filtrer un mélange de sable et d’eau',
        visual: _SupportVisual.filtration,
        icon: Icons.science,
        nodes: ['Sable + eau', 'Filtre', 'Sable retenu', 'Eau filtrée'],
        explanation: 'La filtration retient le sable dans le filtre et laisse passer l’eau. Elle ne rend pas forcément l’eau potable.',
        activity: 'Réaliser une filtration simple',
        materials: 'Un entonnoir, un filtre à café, un récipient, de l’eau et un peu de sable.',
        steps: ['Mélange le sable avec l’eau dans un récipient.', 'Place le filtre dans l’entonnoir.', 'Verse doucement le mélange.', 'Observe le sable retenu et l’eau recueillie.', 'Décris ce que la filtration a séparé.'],
        result: 'Le sable est retenu par le filtre tandis que l’eau traverse le papier.',
        safety: 'Ne bois jamais l’eau obtenue : une filtration scolaire ne garantit pas la potabilité.'
      );
    }
    if (RegExp(r'levier').hasMatch(text)) {
      return const _Support(
        title: 'Principe d’une machine simple',
        showArrows: false,
        icon: Icons.build,
        nodes: ['Effort', 'Point d’appui', 'Charge'],
        explanation: 'Une machine simple peut modifier la direction ou l’intensité de l’effort nécessaire pour déplacer une charge.',
        activity: 'Observer l’effet d’un levier',
        materials: 'Une règle solide, une gomme et un petit objet léger.',
        steps: ['Pose la gomme sous la règle pour former le point d’appui.', 'Place le petit objet à une extrémité.', 'Appuie doucement sur l’autre extrémité.', 'Déplace le point d’appui et compare l’effort ressenti.'],
        result: 'La position du point d’appui influence l’effort nécessaire.',
        safety: 'Utilise uniquement un objet léger et ne dirige jamais la règle vers le visage.'
      );
    }
    if (RegExp(r'carte du togo|situer le togo|pays voisins du togo|frontières du togo').hasMatch(text)) {
      return const _Support(
        title: 'Situer le Togo et ses pays voisins',
        visual: _SupportVisual.togoMap,
        icon: Icons.map_outlined,
        nodes: ['Burkina Faso', 'Ghana', 'Togo', 'Bénin', 'Golfe de Guinée'],
        explanation: 'Le Togo est un pays d’Afrique de l’Ouest. Il est bordé par le Ghana à l’ouest, le Bénin à l’est, le Burkina Faso au nord et le golfe de Guinée au sud. Le dessin est un repère schématique, pas une carte à l’échelle.',
        activity: 'Retrouver le Togo sur une carte de l’Afrique de l’Ouest',
        materials: 'Une carte scolaire de l’Afrique de l’Ouest, une feuille et un crayon.',
        steps: ['Repère le golfe de Guinée au sud.', 'Cherche le Togo au nord du golfe.', 'Repère le Ghana à l’ouest et le Bénin à l’est.', 'Repère le Burkina Faso au nord.', 'Ajoute un titre et une légende à ton croquis.'],
        result: 'Le Togo se situe entre le Ghana et le Bénin, au sud du Burkina Faso et au bord du golfe de Guinée.',
        safety: 'Utilise une carte scolaire fiable pour les frontières exactes et les distances.'
      );
    }
    // La rose des vents ne représente pas les coordonnées géographiques,
    // l'échelle, la légende ou les symboles d'une carte.
    if (RegExp(r'latitude|longitude|coordonnées géographiques|échelle d.une carte|légende d.une carte|symboles cartographiques|calculer une distance sur une carte|projection cartographique').hasMatch(text)) return null;
    if (RegExp(r'points cardinaux|rose des vents|s orienter avec une carte|lire une carte géographique').hasMatch(text)) {
      return const _Support(
        title: 'S’orienter avec les points cardinaux',
        visual: _SupportVisual.compass,
        showArrows: false,
        icon: Icons.navigation,
        nodes: ['Nord', 'Est', 'Sud', 'Ouest'],
        explanation: 'Les quatre points cardinaux servent à décrire une direction et à lire une carte.',
        activity: 'Réaliser une rose des vents',
        materials: 'Une feuille, une règle, un crayon et une boussole si disponible.',
        steps: ['Trace deux lignes perpendiculaires.', 'Place le Nord en haut et le Sud en bas.', 'Inscris l’Est à droite et l’Ouest à gauche.', 'Repère la direction de deux lieux de ton école ou quartier.'],
        result: 'Une direction peut être décrite à partir des points cardinaux.',
        safety: 'Réalise l’activité dans un endroit sûr, avec l’accord de ton enseignant.'
      );
    }
    // La conversion km/m ne suffit pas pour illustrer les autres unités,
    // les vitesses ou les calculs de durée.
    if (RegExp(r'vitesse moyenne|durée du trajet|temps de parcours|mètre par seconde|kilomètres? par heure|\bkm/h\b|\bm/s\b|convertir.*(cm|mm|dm)|millimètre.*centimètre|centimètre.*millimètre').hasMatch(text)) return null;
    if (RegExp(r'kilomètre|kilomètres|km\b|convertir.*distance|distance.*kilométr').hasMatch(text)) {
      return const _Support(
        title: 'Mesurer et convertir une distance en kilomètres',
        visual: _SupportVisual.distance,
        icon: Icons.route,
        nodes: ['1 km', '1 000 m', 'Distance parcourue'],
        explanation: 'Le kilomètre sert à mesurer de grandes distances. Un kilomètre équivaut à mille mètres : 1 km = 1 000 m. Pour convertir des kilomètres en mètres, on multiplie par 1 000.',
        activity: 'Estimer et comparer une distance connue',
        materials: 'Un itinéraire sûr connu avec un adulte, une carte ou un panneau de distance et un cahier.',
        steps: ['Choisis avec un adulte un trajet sûr dont la distance est indiquée.', 'Note la distance en kilomètres.', 'Convertis-la en mètres en multipliant par 1 000.', 'Compare deux distances en utilisant la même unité.'],
        result: '2 km = 2 000 m ; 0,5 km = 500 m. Il faut comparer les distances dans une unité commune.',
        safety: 'Ne parcours pas de route ni de quartier seul pour mesurer une distance. Utilise une carte ou une mesure déjà disponible.'
      );
    }
    // Un tableau de conversion d'unités ne se représente pas par une règle graduée.
    if (RegExp(r'tableau de conversion|conversion des unités de longueur|convertir des unités de longueur|multiples et sous-multiples du mètre|conversion.*(mètre|centimètre|millimètre|décimètre)|convertir.*(mètre|centimètre|millimètre|décimètre)').hasMatch(text)) return null;
    // La règle graduée convient à une mesure directe de longueur,
    // pas aux périmètres, aires, volumes ou conversions d'unités composées.
    if (RegExp(r'périmètre|aire|surface|volume|capacité|conversion.*(mètre carré|mètre cube|litre)|mètres? carrés?|mètres? cubes?').hasMatch(text)) return null;
    if (RegExp(r'mesure des longueurs|mesurer une longueur|unités de longueur|\bcentimètres?\b|\bmillimètres?\b|\bmètres?\b|règle graduée').hasMatch(text)) {
      return const _Support(
        title: 'Mesurer une longueur avec une règle graduée',
        visual: _SupportVisual.ruler,
        icon: Icons.straighten,
        nodes: ['Placer le zéro', 'Aligner l’objet', 'Lire la graduation', 'Noter en cm'],
        explanation: 'Pour mesurer un objet, on aligne son début sur le zéro de la règle, puis on lit la graduation située à son autre extrémité. On écrit toujours l’unité.',
        activity: 'Mesurer deux objets de la classe',
        materials: 'Une règle graduée et deux objets sans danger.',
        steps: ['Place le zéro de la règle au début du premier objet.', 'Lis la graduation à l’autre extrémité.', 'Note la mesure en centimètres.', 'Recommence avec le deuxième objet et compare.'],
        result: 'La longueur est la distance entre les deux extrémités. 1 m = 100 cm.',
        safety: 'Ne pousse pas la règle vers le visage et manipule les objets avec soin.'
      );
    }
    if (RegExp(r'monnaie|franc cfa|calculer un achat|prix total|monnaie rendue').hasMatch(text)) {
      return const _Support(
        title: 'Calculer un achat et la monnaie rendue',
        icon: Icons.payments_outlined,
        nodes: ['Prix des articles', 'Somme donnée', 'Soustraction', 'Monnaie rendue'],
        explanation: 'On additionne les prix pour trouver le total. On soustrait ensuite ce total de la somme donnée pour calculer la monnaie à rendre.',
        activity: 'Simuler un achat au marché',
        materials: 'Des étiquettes de prix et des billets dessinés.',
        steps: ['Choisis deux articles et lis leurs prix.', 'Additionne les deux prix.', 'Choisis une somme suffisante pour payer.', 'Soustrais le total de la somme donnée.'],
        result: 'Monnaie rendue = somme donnée − prix total.',
        safety: 'Utilise de la monnaie fictive pour cette activité.'
      );
    }
    if (RegExp(r'accord du verbe|sujet et verbe|accord sujet-verbe|accord du sujet avec le verbe').hasMatch(text)) {
      return const _Support(
        title: 'La phrase : sujet et verbe',
        icon: Icons.menu_book,
        nodes: ['SUJET', 'VERBE', 'COMPLÉMENT'],
        explanation: 'Le sujet indique qui fait l’action. Le verbe exprime l’action et change selon le sujet. Exemple : Les élèves (sujet) lisent (verbe) un texte (complément).',
        activity: 'Construire et transformer des phrases',
        materials: 'Des étiquettes de mots ou des petits papiers.',
        steps: ['Écris trois sujets : je, nous, les élèves.', 'Choisis le verbe chanter et écris sa forme au présent.', 'Associe chaque sujet à la bonne forme.', 'Souligne le sujet et entoure le verbe dans chaque phrase.'],
        result: 'Je chante ; nous chantons ; les élèves chantent. Le verbe s’accorde avec le sujet.',
        safety: 'Relis les phrases à voix haute pour vérifier qu’elles ont du sens.'
      );
    }
    if (RegExp(r'régime alimentaire|herbivore|carnivore|omnivore').hasMatch(text)) {
      return const _Support(
        title: 'Les animaux et leurs relations alimentaires',
        showArrows: false,
        icon: Icons.pets,
        nodes: ['Trois régimes : herbivore • carnivore • omnivore'],
        explanation: 'Ces cases sont des catégories, pas une chaîne avec des flèches. Un herbivore mange des végétaux ; un carnivore mange d’autres animaux ; un omnivore consomme des aliments d’origine végétale et animale.',
        activity: 'Classer des animaux de son environnement',
        materials: 'Des dessins ou noms d’animaux connus et une feuille.',
        steps: ['Choisis quatre animaux connus.', 'Indique ce que chacun mange, sans le capturer.', 'Classe-les selon leur alimentation.', 'Explique pourquoi chaque animal appartient à cette catégorie en t’appuyant sur son régime.'],
        result: 'Les herbivores consomment des végétaux, les carnivores d’autres animaux et les omnivores des aliments d’origine végétale et animale. Les catégories peuvent varier selon les espèces et les aliments réellement consommés.',
        safety: 'Observe les animaux à distance. Ne touche pas les animaux inconnus et ne détruis pas leurs habitats.'
      );
    }
    if (RegExp(r'métiers|métier|services de proximité|services de la communauté|travailleurs de la communauté').hasMatch(text)) {
      return const _Support(
        title: 'Les métiers et les services de la communauté',
        visual: _SupportVisual.communityMap,
        showArrows: false,
        icon: Icons.groups,
        nodes: ['École', 'Centre de santé', 'Marché', 'Mairie'],
        explanation: 'Les personnes et les services répondent à des besoins différents. Ils contribuent ensemble à la vie de la communauté.',
        activity: 'Réaliser une carte des services du quartier',
        materials: 'Une feuille, un crayon et les noms de services connus.',
        steps: ['Choisis trois services de ton quartier.', 'Écris le besoin auquel chacun répond.', 'Associe un métier à chaque service.', 'Présente une règle de respect pour chaque lieu.'],
        result: 'Une communauté fonctionne grâce à la participation et au respect de ses membres.',
        safety: 'Ne visite aucun lieu sans l’accord d’un adulte responsable.'
      );
    }
    if (RegExp(r'daily routines|wake up|moments of the day').hasMatch(text)) {
      return const _Support(
        title: 'Organiser sa journée en anglais',
        visual: _SupportVisual.dayTimeline,
        showArrows: false,
        icon: Icons.schedule,
        nodes: ['Morning', 'Afternoon', 'Evening', 'Night'],
        explanation: 'Ces mots indiquent les moments de la journée. On peut les utiliser pour présenter ses habitudes et dire quand une action se déroule.',
        activity: 'Présenter quatre moments de sa journée',
        materials: 'Une feuille et un crayon.',
        steps: ['Dessine quatre cases.', 'Écris Morning, Afternoon, Evening et Night.', 'Ajoute une action simple dans chaque case.', 'Présente tes phrases à un camarade en anglais.'],
        result: 'I go to school in the morning. I sleep at night.',
        safety: 'Écoute ton camarade et respecte son rythme de lecture.'
      );
    }
    if (RegExp(r'droits de l.enfant|responsabilités de l.enfant|droits et devoirs de l.enfant|protection de l.enfance').hasMatch(text)) {
      return const _Support(
        title: 'Droits, responsabilités et protection',
        showArrows: false,
        icon: Icons.shield_outlined,
        nodes: ['Droits', 'Respect', 'Responsabilités', 'Protection'],
        explanation: 'Les droits protègent chaque enfant. Les responsabilités adaptées à son âge aident à respecter les autres. En cas de danger, l’enfant demande l’aide d’un adulte responsable.',
        activity: 'Créer une affiche des règles qui protègent les élèves',
        materials: 'Une feuille, des crayons et des exemples de règles de classe.',
        steps: ['Écris deux droits importants des enfants.', 'Ajoute deux responsabilités adaptées à l’école.', 'Choisis une règle pour prévenir les accidents.', 'Présente l’affiche et explique pourquoi ces règles sont utiles.'],
        result: 'Une classe sûre respecte les droits, les règles et la dignité de chaque élève.',
        safety: 'Si une situation de violence ou de danger existe, parle à un adulte de confiance.'
      );
    }
    if (RegExp(r'compréhension de texte|comprendre un texte|production écrite|rédiger un paragraphe|organiser un paragraphe').hasMatch(text)) {
      return const _Support(
        title: 'Méthode pour comprendre et rédiger',
        icon: Icons.edit_note,
        nodes: ['Lire', 'Repérer', 'Organiser', 'Relire'],
        explanation: 'Une bonne réponse s’appuie sur le texte. Un paragraphe clair présente un sujet, développe quelques idées dans un ordre logique et se termine par une conclusion.',
        activity: 'Lire un court texte puis rédiger cinq phrases',
        materials: 'Un petit texte, un cahier et un crayon.',
        steps: ['Lis le texte une première fois.', 'Repère qui, où, quand et ce qui se passe.', 'Écris les idées dans l’ordre.', 'Relis pour corriger les majuscules, les points et les accords.'],
        result: 'Les réponses sont précises et le paragraphe est organisé.',
        safety: 'Respecte les idées des autres et cite le texte lorsque tu justifies une réponse.'
      );
    }
    // Pas de schéma générique : mieux vaut ne rien afficher qu'illustrer la mauvaise notion.
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final support = _support;
    if (support == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Autres supports visuels', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [Icon(support.icon, color: theme.colorScheme.primary), const SizedBox(width: 8), Expanded(child: Text(support.title, style: const TextStyle(fontWeight: FontWeight.bold)))]),
            const SizedBox(height: 14),
            Semantics(
              label: 'Schéma : ${support.nodes.join(', ')}',
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: .55),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: support.visual == _SupportVisual.flow
                    ? Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 10,
                        children: support.nodes.asMap().entries.expand((entry) => [
                          ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 94, minHeight: 54),
                            child: Container(
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: theme.colorScheme.primary.withValues(alpha: .35)),
                              ),
                              child: Text(entry.value, textAlign: TextAlign.center,
                                style: TextStyle(color: theme.colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w700, fontSize: 14, height: 1.25)),
                            ),
                          ),
                          if (support.showArrows && entry.key < support.nodes.length - 1)
                            Icon(Icons.arrow_forward_rounded, size: 22, color: theme.colorScheme.primary),
                        ]).toList(),
                      )
                    : SizedBox(
                        height: 224,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: _SupportDiagramPainter(support.visual, theme.colorScheme),
                          child: const SizedBox.expand(),
                        ),
                      ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(support.explanation, style: const TextStyle(height: 1.45)),
          ],
        ))),
        Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(children: [Icon(Icons.science_outlined), SizedBox(width: 8), Text('Expérience ou activité pratique', style: TextStyle(fontWeight: FontWeight.bold))]),
            const SizedBox(height: 10),
            Text(support.activity, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Matériel : ${support.materials}'),
            const SizedBox(height: 8),
            const Text('Étapes', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            ...support.steps.asMap().entries.map((e) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [CircleAvatar(radius: 10, child: Text('${e.key + 1}', style: const TextStyle(fontSize: 11))), const SizedBox(width: 8), Expanded(child: Text(e.value, style: const TextStyle(height: 1.4)))]))),
            const SizedBox(height: 6),
            Text('Résultat attendu : ${support.result}', style: const TextStyle(height: 1.45)),
            const SizedBox(height: 8),
            Text('Précaution : ${support.safety}', style: TextStyle(height: 1.4, color: theme.colorScheme.error)),
          ],
        ))),
      ]),
    );
  }
}

enum _SupportVisual { flow, compass, togoMap, magnet, sound, foodChain, soilProfile, soilSample, filtration, distance, ruler, communityMap, dayTimeline }

class _SupportDiagramPainter extends CustomPainter {
  final _SupportVisual visual;
  final ColorScheme colors;
  const _SupportDiagramPainter(this.visual, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360, size.height / 224);
    final ink = Paint()..color = colors.onSurface..style = PaintingStyle.stroke..strokeWidth = 2.2..strokeCap = StrokeCap.round;
    final fill = Paint()..color = colors.primaryContainer..style = PaintingStyle.fill;
    final teal = Paint()..color = const Color(0xFF008C78)..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round;
    final blue = Paint()..color = const Color(0xFF2786C7)..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round;
    final orange = Paint()..color = const Color(0xFFE3A12B)..style = PaintingStyle.fill;
    void label(String value, double x, double y, {double width = 110, double font = 12, bool bold = true}) {
      final p = TextPainter(text: TextSpan(text: value, style: TextStyle(color: colors.onSurface, fontSize: font, fontWeight: bold ? FontWeight.w800 : FontWeight.w500)), textDirection: TextDirection.ltr)..layout(maxWidth: width);
      p.paint(canvas, Offset(x, y));
    }
    void arrow(Offset a, Offset b, Paint paint) {
      canvas.drawLine(a, b, paint);
      final d = b-a; if (d.distance == 0) return;
      final u = d/d.distance; final n = Offset(-u.dy,u.dx);
      final path = Path()..moveTo(b.dx,b.dy)..lineTo(b.dx-u.dx*10+n.dx*5,b.dy-u.dy*10+n.dy*5)..lineTo(b.dx-u.dx*10-n.dx*5,b.dy-u.dy*10-n.dy*5)..close();
      canvas.drawPath(path, Paint()..color=paint.color..style=PaintingStyle.fill);
    }
    switch (visual) {
      case _SupportVisual.compass:
        final c=const Offset(180,112);
        canvas.drawCircle(c,82,ink); canvas.drawCircle(c,5,Paint()..color=colors.primary);
        final north=Path()..moveTo(180,22)..lineTo(163,112)..lineTo(180,98)..lineTo(197,112)..close();
        canvas.drawPath(north,Paint()..color=const Color(0xFF087B68)..style=PaintingStyle.fill);
        final south=Path()..moveTo(180,202)..lineTo(163,112)..lineTo(180,126)..lineTo(197,112)..close();
        canvas.drawPath(south,Paint()..color=colors.outline..style=PaintingStyle.fill);
        label('N',171,3,font:16); label('S',171,205,font:16); label('O',78,105,font:16); label('E',273,105,font:16);
        label('Nord',151,35); label('Sud',155,178); break;
      case _SupportVisual.togoMap:
        label('AFRIQUE DE L’OUEST — REPÈRE SCHÉMATIQUE',12,4,width:330,font:12);
        final togoOutline=Path()
          ..moveTo(158,47)..lineTo(202,47)..lineTo(196,75)..lineTo(207,99)
          ..lineTo(197,126)..lineTo(205,151)..lineTo(188,180)
          ..lineTo(162,173)..lineTo(154,145)..lineTo(164,116)
          ..lineTo(154,86)..close();
        canvas.drawPath(togoOutline,fill);
        canvas.drawPath(togoOutline,ink);
        label('BURKINA FASO',125,24,width:115,font:10);
        label('GHANA',48,96,width:70); label('TOGO',158,101,width:55,font:14);
        label('BÉNIN',245,96,width:70); label('GOLFE DE GUINÉE',116,190,width:150,font:11);
        arrow(const Offset(180,44),const Offset(180,30),teal);
        label('N',174,13,font:12); label('Lomé',181,151,width:55,font:10);
        canvas.drawCircle(const Offset(181,165),4,orange); break;
      case _SupportVisual.magnet:
        label('PÔLES OPPOSÉS : ATTRACTION',78,4,width:220,font:11);
        canvas.drawRect(const Rect.fromLTWH(28,34,65,38),Paint()..color=const Color(0xFFCB4D4D));
        canvas.drawRect(const Rect.fromLTWH(93,34,65,38),Paint()..color=const Color(0xFF347CC2));
        canvas.drawRect(const Rect.fromLTWH(202,34,65,38),Paint()..color=const Color(0xFFCB4D4D));
        canvas.drawRect(const Rect.fromLTWH(267,34,65,38),Paint()..color=const Color(0xFF347CC2));
        canvas.drawRect(const Rect.fromLTWH(28,34,130,38),ink);
        canvas.drawRect(const Rect.fromLTWH(202,34,130,38),ink);
        label('N',49,43,width:25,font:18); label('S',114,43,width:25,font:18);
        label('N',223,43,width:25,font:18); label('S',288,43,width:25,font:18);
        arrow(const Offset(168,53),const Offset(181,53),teal);
        arrow(const Offset(192,53),const Offset(179,53),teal);
        label('PÔLES IDENTIQUES : RÉPULSION',65,104,width:250,font:11);
        canvas.drawRect(const Rect.fromLTWH(28,137,65,38),Paint()..color=const Color(0xFFCB4D4D));
        canvas.drawRect(const Rect.fromLTWH(93,137,65,38),Paint()..color=const Color(0xFF347CC2));
        canvas.drawRect(const Rect.fromLTWH(202,137,65,38),Paint()..color=const Color(0xFF347CC2));
        canvas.drawRect(const Rect.fromLTWH(267,137,65,38),Paint()..color=const Color(0xFFCB4D4D));
        canvas.drawRect(const Rect.fromLTWH(28,137,130,38),ink);
        canvas.drawRect(const Rect.fromLTWH(202,137,130,38),ink);
        label('N',49,146,width:25,font:18); label('S',114,146,width:25,font:18);
        label('S',223,146,width:25,font:18); label('N',288,146,width:25,font:18);
        arrow(const Offset(180,156),const Offset(163,156),teal);
        arrow(const Offset(180,156),const Offset(197,156),teal);
        label('Même pôle face à face : les aimants s’éloignent.',47,190,width:270,font:10); break;
      case _SupportVisual.sound:
        canvas.drawCircle(const Offset(48,112),22,fill); canvas.drawCircle(const Offset(48,112),22,ink); label('source',23,145,width:55,font:10);
        for(int i=0;i<4;i++){canvas.drawArc(Rect.fromCircle(center:const Offset(65,112),radius:30+i*19),-0.95,1.9,false,blue..strokeWidth=2.2);}
        canvas.drawCircle(const Offset(302,112),24,fill); canvas.drawCircle(const Offset(302,112),24,ink); label('oreille',274,145,width:60,font:10);
        arrow(const Offset(145,112),const Offset(260,112),teal); label('vibrations dans un milieu matériel',105,62,width:180,font:11); label('Pas de propagation dans le vide',105,181,width:190,font:10); break;
      case _SupportVisual.foodChain:
        final names=['HERBE','CRIQUET','GRENOUILLE','SERPENT'];
        for(int i=0;i<4;i++){final x=8+i*90.0;canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,72,78,58),const Radius.circular(10)),fill);canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,72,78,58),const Radius.circular(10)),ink);label(names[i],x+5,94,width:68,font:10);if(i<3)arrow(Offset(x+79,101),Offset(x+89,101),teal);}
        label('La flèche va de l’aliment vers celui qui le mange.',32,163,width:300,font:11); break;
      case _SupportVisual.soilProfile:
        label('PROFIL SIMPLIFIÉ DU SOL',18,5,width:250,font:12);
        canvas.drawRect(const Rect.fromLTWH(45,38,270,36),Paint()..color=const Color(0xFF5C3D2E));
        canvas.drawRect(const Rect.fromLTWH(45,74,270,50),Paint()..color=const Color(0xFFB87943));
        canvas.drawRect(const Rect.fromLTWH(45,124,270,48),Paint()..color=const Color(0xFFD8B56C));
        canvas.drawRect(const Rect.fromLTWH(45,172,270,30),Paint()..color=const Color(0xFF9B9B91));
        label('Litière / humus',55,48,width:130,font:10); label('Horizon A',55,91); label('Horizon B',55,141); label('Roche mère altérée',55,179,width:160,font:10);
        label('Épaisseurs variables selon le sol',45,207,width:240,font:10,bold:false); break;
      case _SupportVisual.soilSample:
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(125,28,110,170),const Radius.circular(15)),Paint()..color=const Color(0xFFB9DDEB)..style=PaintingStyle.fill);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(125,28,110,170),const Radius.circular(15)),ink);
        canvas.drawRect(const Rect.fromLTWH(127,139,106,57),Paint()..color=const Color(0xFFB87943));
        canvas.drawRect(const Rect.fromLTWH(127,110,106,29),Paint()..color=const Color(0xFFD6B46E));
        canvas.drawRect(const Rect.fromLTWH(127,76,106,34),Paint()..color=const Color(0xFFB9DDEB));
        label('matières flottantes',240,78,width:112,font:10); label('eau plus claire',240,112,width:100,font:10); label('particules déposées',240,151,width:112,font:10); label('Après repos',18,202,width:100,font:11); break;
      case _SupportVisual.filtration:
        canvas.drawPath(Path()..moveTo(100,42)..lineTo(260,42)..lineTo(205,120)..lineTo(155,120)..close(),fill);
        canvas.drawPath(Path()..moveTo(100,42)..lineTo(260,42)..lineTo(205,120)..lineTo(155,120)..close(),ink);
        canvas.drawLine(const Offset(154,80),const Offset(206,80),Paint()..color=const Color(0xFFB87943)..strokeWidth=7);
        canvas.drawLine(const Offset(180,120),const Offset(180,164),blue);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(145,164,70,40),const Radius.circular(8)),fill); canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(145,164,70,40),const Radius.circular(8)),ink);
        label('sable + eau',8,35,width:90); label('filtre',270,70,width:65); label('eau filtrée',235,174,width:100); label('Le filtre retient le sable.',70,208,width:220,font:10); break;
      case _SupportVisual.distance:
      case _SupportVisual.ruler:
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(28,82,304,58),const Radius.circular(10)),fill); canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(28,82,304,58),const Radius.circular(10)),ink);
        for(int i=0;i<=20;i++){final x=38+i*14.2;canvas.drawLine(Offset(x,84),Offset(x,i%5==0?112:98),ink);}
        label(visual==_SupportVisual.distance?'1 km = 1 000 m':'Aligner le début sur zéro',58,48,width:250,font:13);
        label(visual==_SupportVisual.distance?'km → m : multiplier par 1 000':'Lire la graduation à l’extrémité',55,160,width:250,font:11); break;
      case _SupportVisual.communityMap:
        canvas.drawRect(const Rect.fromLTWH(30,35,300,155),fill); canvas.drawRect(const Rect.fromLTWH(30,35,300,155),ink);
        canvas.drawLine(const Offset(30,112),const Offset(330,112),Paint()..color=const Color(0xFFB7A27A)..strokeWidth=16);
        canvas.drawLine(const Offset(180,35),const Offset(180,190),Paint()..color=const Color(0xFFB7A27A)..strokeWidth=12);
        final places=[('ÉCOLE',52,53),('SANTÉ',212,53),('MARCHÉ',52,137),('MAIRIE',212,137)];
        for(final p in places){canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(p.$2.toDouble(),p.$3.toDouble(),92,28),const Radius.circular(7)),Paint()..color=colors.surface..style=PaintingStyle.fill);label(p.$1,p.$2.toDouble()+8,p.$3.toDouble()+8,width:78,font:10);}
        label('Croquis de repérage, non à l’échelle',68,202,width:240,font:10,bold:false); break;
      case _SupportVisual.dayTimeline:
        final times=['MORNING','AFTERNOON','EVENING','NIGHT'];
        for(int i=0;i<4;i++){final x=10+i*90.0;canvas.drawCircle(Offset(x+35,90),22,fill);canvas.drawCircle(Offset(x+35,90),22,ink);label('${i+1}',x+30,80,width:20,font:14);label(times[i],x,132,width:78,font:10);if(i<3)arrow(Offset(x+59,90),Offset(x+87,90),teal);}
        label('Les moments de la journée',90,184,width:190,font:11); break;
      case _SupportVisual.flow: break;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SupportDiagramPainter old) => old.visual != visual || old.colors != colors;
}

class _Support {
  final String title, explanation, activity, materials, result, safety;
  final IconData icon;
  final List<String> nodes, steps;
  final bool showArrows;
  final _SupportVisual visual;
  const _Support({required this.title, required this.icon, required this.nodes, required this.explanation, required this.activity, required this.materials, required this.steps, required this.result, required this.safety, this.showArrows = true, this.visual = _SupportVisual.flow});
}
