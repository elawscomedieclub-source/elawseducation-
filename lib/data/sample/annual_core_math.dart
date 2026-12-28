import '../models/models.dart';

class AnnualMathUnit {
  final SchoolLevel level;
  final String code, title, lessonId, lessonTitle, summary, content;
  final int unitOrder;
  final List<String> keyPoints;
  final List<Exercise> exercises;
  const AnnualMathUnit({
    required this.level, required this.code, required this.unitOrder,
    required this.title, required this.lessonId, required this.lessonTitle,
    required this.summary, required this.content, required this.keyPoints,
    required this.exercises,
  });
  String get subjectId => switch (level) { SchoolLevel.cp1 => 'cp1_math', SchoolLevel.cp2 => 'cp2_math', SchoolLevel.ce1 => 'ce1_math', SchoolLevel.ce2 => 'ce2_math', SchoolLevel.cm1 => 'cm1_math', SchoolLevel.cm2 => 'cm2_math', _ => 'core_math_$code' };
  String get chapterId => 'core_math_${code}_unit_${unitOrder}';
}

const annualMathUnits = <AnnualMathUnit>[
  AnnualMathUnit(level: SchoolLevel.cp1,code:'cp1',unitOrder:1,title:'Les nombres de 1 à 20',lessonId:'core_math_cp1_numbers',lessonTitle:'Compter et comparer jusqu’à 20',summary:'Compter, lire, écrire et comparer les nombres jusqu’à 20.',content:'Compte les objets un à un en associant chaque objet à un nombre. Les nombres de 1 à 20 sont rangés dans un ordre. Après 9 vient 10. Pour comparer deux groupes, utilise : plus que, moins que ou autant que.',keyPoints:['Compter les objets un à un','10 vient après 9','Comparer les groupes en comptant'],exercises:[
    Exercise(id:'core_math_cp1_n1',lessonId:'core_math_cp1_numbers',question:'Quel nombre vient après 9 ?',options:['8','10','7'],correctIndex:1,difficulty:ExerciseDifficulty.easy,explanation:'Après 9 vient 10.'),
    Exercise(id:'core_math_cp1_n2',lessonId:'core_math_cp1_numbers',question:'Quel nombre est le plus grand ?',options:['14','12','11'],correctIndex:0,difficulty:ExerciseDifficulty.easy,explanation:'14 est plus grand que 12 et 11.'),
    Exercise(id:'core_math_cp1_n3',lessonId:'core_math_cp1_numbers',question:'Combien font 5 objets et 3 objets de plus ?',options:['7','8','9'],correctIndex:1,difficulty:ExerciseDifficulty.medium,explanation:'5 + 3 = 8 objets.'),
  ]),
  AnnualMathUnit(level:SchoolLevel.cp1,code:'cp1',unitOrder:2,title:'Addition et soustraction',lessonId:'core_math_cp1_operations',lessonTitle:'Ajouter et enlever',summary:'Résoudre des additions et soustractions simples.',content:'L’addition réunit deux quantités. Exemple : 3 mangues et 2 mangues font 5 mangues, donc 3 + 2 = 5. La soustraction enlève une quantité. Exemple : 6 crayons moins 1 crayon donnent 5 crayons, donc 6 − 1 = 5. Utilise des objets ou des dessins pour vérifier.',keyPoints:['Addition joins quantities','Subtraction removes a quantity','Utiliser des objets ou des dessins pour vérifier'],exercises:[
    Exercise(id:'core_math_cp1_o1',lessonId:'core_math_cp1_operations',question:'Combien font 4 + 3 ?',options:['6','7','8'],correctIndex:1,difficulty:ExerciseDifficulty.easy,explanation:'4 + 3 = 7.'),
    Exercise(id:'core_math_cp1_o2',lessonId:'core_math_cp1_operations',question:'Combien font 8 − 2 ?',options:['5','6','7'],correctIndex:1,difficulty:ExerciseDifficulty.easy,explanation:'8 − 2 = 6.'),
    Exercise(id:'core_math_cp1_o3',lessonId:'core_math_cp1_operations',question:'Afi a 5 oranges et en reçoit 2 autres. Combien d’oranges possède-t-elle maintenant ?',options:['7','3','10'],correctIndex:0,difficulty:ExerciseDifficulty.medium,explanation:'5 + 2 = 7 oranges.'),
  ]),
  AnnualMathUnit(level:SchoolLevel.cp2,code:'cp2',unitOrder:1,title:'Dizaines et unités',lessonId:'core_math_cp2_placevalue',lessonTitle:'Dizaines et unités to 100',summary:'Décomposer un nombre en dizaines et unités.',content:'Dix unités forment une dizaine. Dans 34, le chiffre 3 représente trois dizaines (30) et le chiffre 4 représente quatre unités. Ainsi, 34 = 30 + 4. Regroupe des bâtonnets par paquets de dix pour comprendre la valeur des chiffres.',keyPoints:['10 unités = 1 dizaine','34 = 3 dizaines + 4 unités','La position d’un chiffre détermine sa valeur'],exercises:[
    Exercise(id:'core_math_cp2_p1',lessonId:'core_math_cp2_placevalue',question:'Combien de dizaines y a-t-il dans 52 ?',options:['5','2','7'],correctIndex:0,difficulty:ExerciseDifficulty.easy,explanation:'52 contient 5 dizaines et 2 unités.'),
    Exercise(id:'core_math_cp2_p2',lessonId:'core_math_cp2_placevalue',question:'Décompose 36 en dizaines et unités.',options:['3 dizaines et 6 unités','6 dizaines et 3 unités','36 dizaines'],correctIndex:0,difficulty:ExerciseDifficulty.easy,explanation:'36 = 30 + 6.'),
    Exercise(id:'core_math_cp2_p3',lessonId:'core_math_cp2_placevalue',question:'Combien font 4 dizaines ?',options:['4','14','40'],correctIndex:2,difficulty:ExerciseDifficulty.easy,explanation:'4 dizaines = 40 unités.'),
  ]),
  AnnualMathUnit(level:SchoolLevel.cp2,code:'cp2',unitOrder:2,title:'Addition et soustraction to 100',lessonId:'core_math_cp2_addsub',lessonTitle:'Calculer jusqu’à 100',summary:'Additionner et soustraire en utilisant les dizaines et unités.',content:'Pour calculer 27 + 15, ajoute soigneusement les dizaines et les unités : 27 + 10 = 37, puis 37 + 5 = 42. Pour soustraire, 54 − 20 = 34, car on enlève deux dizaines. Lorsque c’est possible, vérifie le résultat avec l’opération inverse.',keyPoints:['Additionner d’abord les dizaines si cela facilite le calcul','Décomposer les nombres en dizaines et unités','Vérifier avec l’opération inverse'],exercises:[
    Exercise(id:'core_math_cp2_a1',lessonId:'core_math_cp2_addsub',question:'Combien font 27 + 15 ?',options:['32','42','52'],correctIndex:1,difficulty:ExerciseDifficulty.medium,explanation:'27 + 10 = 37, puis +5 = 42.'),
    Exercise(id:'core_math_cp2_a2',lessonId:'core_math_cp2_addsub',question:'Combien font 64 − 20 ?',options:['44','46','54'],correctIndex:0,difficulty:ExerciseDifficulty.easy,explanation:'64 − 2 dizaines = 44.'),
    Exercise(id:'core_math_cp2_a3',lessonId:'core_math_cp2_addsub',question:'Quelle opération permet de vérifier 35 + 8 = 43 ?',options:['43 − 8 = 35','43 + 8 = 35','35 − 8 = 43'],correctIndex:0,difficulty:ExerciseDifficulty.medium,explanation:'La soustraction 43 − 8 permet de vérifier l’addition.'),
  ]),
  AnnualMathUnit(level:SchoolLevel.ce1,code:'ce1',unitOrder:1,title:'Les nombres jusqu’à 1 000',lessonId:'core_math_ce1_thousands',lessonTitle:'Centaines, dizaines et unités',summary:'Lire, écrire et décomposer les nombres jusqu’à 1 000.',content:'Cent unités forment une centaine, soit dix dizaines. Dans 482, le chiffre 4 représente quatre centaines, le 8 représente huit dizaines et le 2 représente deux unités. On écrit 482 = 400 + 80 + 2. Pour comparer des nombres, regarde d’abord les centaines, puis les dizaines et enfin les unités.',keyPoints:['10 dizaines = 100','482 = 400 + 80 + 2','Comparer d’abord les centaines, puis les dizaines et les unités'],exercises:[
    Exercise(id:'core_math_ce1_h1',lessonId:'core_math_ce1_thousands',question:'Quelle est la valeur du chiffre 6 dans 653 ?',options:['6','60','600'],correctIndex:2,difficulty:ExerciseDifficulty.easy,explanation:'Le 6 est au rang des centaines : 600.'),
    Exercise(id:'core_math_ce1_h2',lessonId:'core_math_ce1_thousands',question:'Quel nombre est le plus grand ?',options:['482','428','248'],correctIndex:0,difficulty:ExerciseDifficulty.medium,explanation:'482 a 4 centaines, 428 aussi, mais 8 dizaines est supérieur à 2.'),
    Exercise(id:'core_math_ce1_h3',lessonId:'core_math_ce1_thousands',question:'Décompose 371.',options:['300 + 70 + 1','30 + 7 + 1','300 + 7 + 10'],correctIndex:0,difficulty:ExerciseDifficulty.medium,explanation:'371 = 300 + 70 + 1.'),
  ]),
  AnnualMathUnit(level:SchoolLevel.ce1,code:'ce1',unitOrder:2,title:'La multiplication par groupes égaux',lessonId:'core_math_ce1_multiplication',lessonTitle:'Groupes égaux et multiplication',summary:'Comprendre la multiplication comme addition répétée.',content:'La multiplication permet de compter des groupes égaux. Trois sachets contenant chacun quatre oranges renferment 4 + 4 + 4 = 12 oranges. On écrit 3 × 4 = 12. On peut inverser l’ordre des facteurs : 3 × 4 et 4 × 3 donnent le même produit.',keyPoints:['La multiplication permet de compter des groupes égaux','3 × 4 = 4 + 4 + 4 = 12','Learn multiplication tables gradually'],exercises:[
    Exercise(id:'core_math_ce1_m1',lessonId:'core_math_ce1_multiplication',question:'Combien font 3 × 4 ?',options:['7','12','16'],correctIndex:1,difficulty:ExerciseDifficulty.easy,explanation:'3 groupes de 4 font 12.'),
    Exercise(id:'core_math_ce1_m2',lessonId:'core_math_ce1_multiplication',question:'Combien font 5 groupes de 2 ?',options:['7','10','12'],correctIndex:1,difficulty:ExerciseDifficulty.medium,explanation:'5 × 2 = 10.'),
    Exercise(id:'core_math_ce1_m3',lessonId:'core_math_ce1_multiplication',question:'Quelle addition correspond à 4 × 3 ?',options:['3 + 3 + 3 + 3','4 + 3','4 + 4 + 4 + 4'],correctIndex:0,difficulty:ExerciseDifficulty.medium,explanation:'4 × 3 correspond à quatre groupes de trois.'),
  ]),
  AnnualMathUnit(level:SchoolLevel.ce2,code:'ce2',unitOrder:1,title:'La division et le partage équitable',lessonId:'core_math_ce2_division',lessonTitle:'Partager en parts égales',summary:'Partager une quantité en groupes égaux.',content:'La division permet de partager une quantité en parts égales. Si 12 crayons sont partagés entre 3 élèves, chacun reçoit 4 crayons : 12 ÷ 3 = 4. La multiplication vérifie la division : 3 × 4 = 12. Les objets qui restent constituent le reste.',keyPoints:['La division permet de partager en parts égales','12 ÷ 3 = 4','Vérifier la division avec la multiplication'],exercises:[
    Exercise(id:'core_math_ce2_d1',lessonId:'core_math_ce2_division',question:'Partage 15 mangues entre 5 enfants. Combien chaque enfant reçoit-il ?',options:['2','3','5'],correctIndex:1,difficulty:ExerciseDifficulty.easy,explanation:'15 ÷ 5 = 3 mangues par enfant.'),
    Exercise(id:'core_math_ce2_d2',lessonId:'core_math_ce2_division',question:'Combien font 20 ÷ 4 ?',options:['4','5','6'],correctIndex:1,difficulty:ExerciseDifficulty.easy,explanation:'20 partagé en 4 groupes égaux donne 5.'),
    Exercise(id:'core_math_ce2_d3',lessonId:'core_math_ce2_division',question:'Quelle multiplication permet de vérifier 18 ÷ 3 = 6 ?',options:['3 × 6 = 18','18 × 3 = 6','6 + 3 = 18'],correctIndex:0,difficulty:ExerciseDifficulty.medium,explanation:'3 × 6 = 18 vérifie le quotient.'),
  ]),
  AnnualMathUnit(level:SchoolLevel.ce2,code:'ce2',unitOrder:2,title:'La longueur et sa mesure',lessonId:'core_math_ce2_length',lessonTitle:'Mesurer une longueur',summary:'Choisir une unité et convertir mètre et centimètre.',content:'Utilise une règle ou un mètre ruban pour mesurer une longueur. Un mètre vaut 100 centimètres. On peut mesurer un crayon en centimètres et une salle de classe en mètres. Place le début de l’objet sur zéro et lis attentivement la graduation.',keyPoints:['1 m = 100 cm','Utiliser les centimètres pour les petits objets','Start measuring at zero'],exercises:[
    Exercise(id:'core_math_ce2_l1',lessonId:'core_math_ce2_length',question:'Combien de centimètres y a-t-il dans 1 mètre ?',options:['10','100','1,000'],correctIndex:1,difficulty:ExerciseDifficulty.easy,explanation:'1 m = 100 cm.'),
    Exercise(id:'core_math_ce2_l2',lessonId:'core_math_ce2_length',question:'Quelle unité convient pour mesurer un crayon ?',options:['Centimetre','Kilometre','Hectare'],correctIndex:0,difficulty:ExerciseDifficulty.easy,explanation:'Le centimètre convient à un petit objet.'),
    Exercise(id:'core_math_ce2_l3',lessonId:'core_math_ce2_length',question:'Un ruban mesure 50 cm. Quelle longueur faut-il ajouter pour obtenir 1 m ?',options:['25 cm','50 cm','100 cm'],correctIndex:1,difficulty:ExerciseDifficulty.medium,explanation:'100 − 50 = 50 cm.'),
  ]),
  AnnualMathUnit(level:SchoolLevel.cm1,code:'cm1',unitOrder:1,title:'Les fractions',lessonId:'core_math_cm1_fractions',lessonTitle:'Comprendre les fractions',summary:'Représenter une fraction d’un tout partagé en parts égales.',content:'Une fraction représente une ou plusieurs parts égales d’un tout. Dans 3/4, le dénominateur 4 indique que le tout est partagé en quatre parts égales ; le numérateur 3 indique que trois parts sont prises. On peut représenter une fraction avec du papier plié, un rectangle ou une droite graduée.',keyPoints:['Les parts doivent être égales','Dénominateur = nombre total de parts égales','Numérateur = nombre de parts prises'],exercises:[
    Exercise(id:'core_math_cm1_f1',lessonId:'core_math_cm1_fractions',question:'Dans 2/5, que représente le nombre 5 ?',options:['Nombre total de parts égales','Nombre de parts prises','Le nombre entier 5 uniquement'],correctIndex:0,difficulty:ExerciseDifficulty.easy,explanation:'Le dénominateur 5 indique cinq parts égales.'),
    Exercise(id:'core_math_cm1_f2',lessonId:'core_math_cm1_fractions',question:'Quelle fraction représente 3 parts sur 4 parts égales ?',options:['3/4','4/3','1/4'],correctIndex:0,difficulty:ExerciseDifficulty.easy,explanation:'Trois parts choisies sur quatre donnent 3/4.'),
    Exercise(id:'core_math_cm1_f3',lessonId:'core_math_cm1_fractions',question:'Quel dessin peut représenter une fraction ?',options:['Un rectangle partagé en parts égales','Un rectangle partagé en parts inégales','A list of names'],correctIndex:0,difficulty:ExerciseDifficulty.medium,explanation:'Un rectangle partagé en parts égales représente une fraction.'),
  ]),
  AnnualMathUnit(level:SchoolLevel.cm1,code:'cm1',unitOrder:2,title:'Le périmètre et l’aire',lessonId:'core_math_cm1_measure',lessonTitle:'Le périmètre et l’aire d’un rectangle',summary:'Calculer le périmètre et l’aire d’un rectangle.',content:'Le périmètre est la longueur totale du contour d’une figure. Pour un rectangle, P = 2 × (longueur + largeur). L’aire mesure la surface intérieure. Pour un rectangle, A = longueur × largeur. Utilise les bonnes unités : cm ou m pour le périmètre, cm² ou m² pour l’aire.',keyPoints:['Périmètre = longueur du contour','P = 2 × (L + l)','Aire = longueur × largeur','L’aire s’exprime en unités carrées'],exercises:[
    Exercise(id:'core_math_cm1_m1',lessonId:'core_math_cm1_measure',question:'Un rectangle mesure 5 cm sur 3 cm. Quel est son périmètre ?',options:['8 cm','15 cm','16 cm'],correctIndex:2,difficulty:ExerciseDifficulty.medium,explanation:'P = 2 × (5 + 3) = 16 cm.'),
    Exercise(id:'core_math_cm1_m2',lessonId:'core_math_cm1_measure',question:'Quelle est l’aire d’un rectangle de 5 cm × 3 cm ?',options:['8 cm²','15 cm²','16 cm²'],correctIndex:1,difficulty:ExerciseDifficulty.medium,explanation:'A = 5 × 3 = 15 cm².'),
    Exercise(id:'core_math_cm1_m3',lessonId:'core_math_cm1_measure',question:'Quelle unité convient pour exprimer une aire ?',options:['cm²','cm uniquement','litre'],correctIndex:0,difficulty:ExerciseDifficulty.easy,explanation:'L’aire s’exprime en unités carrées.'),
  ]),
  AnnualMathUnit(level:SchoolLevel.cm2,code:'cm2',unitOrder:1,title:'Les nombres décimaux',lessonId:'core_math_cm2_decimals',lessonTitle:'Dixièmes et centièmes',summary:'Lire et comparer des nombres décimaux simples.',content:'Un nombre décimal comporte une partie entière et une partie décimale, séparées par une virgule. Dans 3,4, le 3 est la partie entière et le 4 représente quatre dixièmes. Dans 3,45, le 4 est le chiffre des dixièmes et le 5 celui des centièmes. Aligne les virgules pour additionner ou comparer des nombres décimaux.',keyPoints:['3.4 = 3 + 4/10','Le premier chiffre après la virgule indique les dixièmes','Aligner les virgules'],exercises:[
    Exercise(id:'core_math_cm2_dec1',lessonId:'core_math_cm2_decimals',question:'Dans 2,7, que représente le chiffre 7 ?',options:['7 dixièmes','7 centaines','7 unités'],correctIndex:0,difficulty:ExerciseDifficulty.easy,explanation:'Le 7 est au rang des dixièmes.'),
    Exercise(id:'core_math_cm2_dec2',lessonId:'core_math_cm2_decimals',question:'Quel nombre est le plus grand ?',options:['4.8','4.5','4.2'],correctIndex:0,difficulty:ExerciseDifficulty.easy,explanation:'4.8 est supérieur à 4.5 et 4.2.'),
    Exercise(id:'core_math_cm2_dec3',lessonId:'core_math_cm2_decimals',question:'Combien font 1,2 + 0,3 ?',options:['1.5','1.23','2.5'],correctIndex:0,difficulty:ExerciseDifficulty.medium,explanation:'1.2 + 0.3 = 1.5.'),
  ]),
  AnnualMathUnit(level:SchoolLevel.cm2,code:'cm2',unitOrder:2,title:'Les situations de proportionnalité',lessonId:'core_math_cm2_proportion',lessonTitle:'Le double et la moitié',summary:'Résoudre des situations simples de double et de moitié.',content:'Si un article coûte 100 F CFA, deux articles identiques coûtent 200 F CFA : le prix est doublé. La moitié de 12 est 6, car 6 + 6 = 12. Utilise un tableau pour organiser les quantités et les prix lorsqu’ils sont proportionnels.',keyPoints:['Double = multiplier par 2','Moitié = diviser par 2','Un tableau simple aide à comparer les quantités'],exercises:[
    Exercise(id:'core_math_cm2_prop1',lessonId:'core_math_cm2_proportion',question:'Quel est le double de 35 ?',options:['60','70','75'],correctIndex:1,difficulty:ExerciseDifficulty.easy,explanation:'Le double de 35 est 35 × 2 = 70.'),
    Exercise(id:'core_math_cm2_prop2',lessonId:'core_math_cm2_proportion',question:'Quelle est la moitié de 48 ?',options:['12','24','36'],correctIndex:1,difficulty:ExerciseDifficulty.easy,explanation:'48 ÷ 2 = 24.'),
    Exercise(id:'core_math_cm2_prop3',lessonId:'core_math_cm2_proportion',question:'Un cahier coûte 150 F CFA. Combien coûtent deux cahiers ?',options:['200 CFA','250 CFA','300 CFA'],correctIndex:2,difficulty:ExerciseDifficulty.medium,explanation:'150 × 2 = 300 CFA.'),
  ]),

  AnnualMathUnit(level:SchoolLevel.cp1,code:'cp1',unitOrder:3,title:'Formes et positions',lessonId:'core_math_cp1_shapes',lessonTitle:'Reconnaître les formes et se repérer',summary:'Reconnaître les formes simples et décrire leur position.',content:'Observe les objets autour de toi. Un cercle est rond, un triangle possède trois côtés et un rectangle possède quatre côtés avec des angles droits. Pour te repérer, utilise les mots devant, derrière, à côté, au-dessus et en dessous. Dessine les formes puis nomme-les.',keyPoints:['Le triangle a 3 côtés','Le rectangle a 4 côtés et 4 angles droits','Utiliser des mots de position'],exercises:[
    Exercise(id:'core_math_cp1_sh1',lessonId:'core_math_cp1_shapes',question:'Combien de côtés a un triangle ?',options:['2','3','4'],correctIndex:1,explanation:'Un triangle possède trois côtés.'),
    Exercise(id:'core_math_cp1_sh2',lessonId:'core_math_cp1_shapes',question:'Quelle forme est ronde ?',options:['Le cercle','Le rectangle','Le triangle'],correctIndex:0,explanation:'Le cercle est une forme ronde.'),
    Exercise(id:'core_math_cp1_sh3',lessonId:'core_math_cp1_shapes',question:'Le livre est sur la table. Où est le livre ?',options:['Sous la table','Sur la table','Derrière la table'],correctIndex:1,explanation:'La phrase indique que le livre est sur la table.'),
  ]),
  AnnualMathUnit(level:SchoolLevel.cp2,code:'cp2',unitOrder:3,title:'Calendrier et monnaie',lessonId:'core_math_cp2_time_money',lessonTitle:'Lire le calendrier et compter l’argent',summary:'Lire les jours de la semaine et résoudre de petits achats.',content:'Une semaine compte sept jours. Le calendrier indique les jours, les dates et les mois. Pour compter de l’argent, additionne les valeurs des pièces ou billets. Si un article coûte 200 F et tu donnes 500 F, la monnaie rendue est 500 − 200 = 300 F.',keyPoints:['Une semaine compte 7 jours','Lire la date sur le calendrier','Monnaie rendue = somme donnée − prix'],exercises:[
    Exercise(id:'core_math_cp2_tm1',lessonId:'core_math_cp2_time_money',question:'Combien de jours compte une semaine ?',options:['5','7','10'],correctIndex:1,difficulty:ExerciseDifficulty.easy,explanation:'Une semaine compte sept jours.'),
    Exercise(id:'core_math_cp2_tm2',lessonId:'core_math_cp2_time_money',question:'Un cahier coûte 200 F. Tu donnes 500 F. Quelle monnaie ?',options:['200 F','300 F','700 F'],correctIndex:1,difficulty:ExerciseDifficulty.medium,explanation:'500 − 200 = 300 F.'),
    Exercise(id:'core_math_cp2_tm3',lessonId:'core_math_cp2_time_money',question:'Quel jour vient après mardi ?',options:['Lundi','Mercredi','Vendredi'],correctIndex:1,difficulty:ExerciseDifficulty.easy,explanation:'Après mardi vient mercredi.'),
  ]),
  AnnualMathUnit(level:SchoolLevel.ce1,code:'ce1',unitOrder:3,title:'Tables et problèmes de multiplication',lessonId:'core_math_ce1_tables',lessonTitle:'Utiliser les tables pour résoudre un problème',summary:'Mobiliser les tables de multiplication dans des situations concrètes.',content:'Les tables de multiplication permettent de calculer rapidement des groupes égaux. Pour résoudre un problème, repère le nombre de groupes et le nombre d’objets par groupe. Écris l’opération, calcule puis vérifie si la réponse est raisonnable.',keyPoints:['Repérer les groupes égaux','Choisir la multiplication','Écrire une phrase réponse'],exercises:[
    Exercise(id:'core_math_ce1_t1',lessonId:'core_math_ce1_tables',question:'4 sachets contiennent 5 bonbons chacun. Combien de bonbons ?',options:['9','20','25'],correctIndex:1,difficulty:ExerciseDifficulty.medium,explanation:'4 × 5 = 20 bonbons.'),
    Exercise(id:'core_math_ce1_t2',lessonId:'core_math_ce1_tables',question:'Quelle opération convient pour 6 rangées de 3 chaises ?',options:['6 × 3','6 − 3','6 ÷ 3'],correctIndex:0,difficulty:ExerciseDifficulty.medium,explanation:'Six groupes de trois se calculent par 6 × 3.'),
    Exercise(id:'core_math_ce1_t3',lessonId:'core_math_ce1_tables',question:'8 × 4 = ?',options:['24','32','36'],correctIndex:1,difficulty:ExerciseDifficulty.easy,explanation:'8 fois 4 donne 32.'),
  ]),
  AnnualMathUnit(level:SchoolLevel.ce2,code:'ce2',unitOrder:3,title:'Masse et capacité',lessonId:'core_math_ce2_mass_capacity',lessonTitle:'Mesurer la masse et la capacité',summary:'Choisir kilogramme, gramme, litre et millilitre.',content:'La masse indique la quantité de matière d’un objet. On utilise le kilogramme (kg) ou le gramme (g). La capacité indique la quantité de liquide qu’un récipient peut contenir : litre (L) et millilitre (mL). 1 kg = 1 000 g et 1 L = 1 000 mL.',keyPoints:['1 kg = 1 000 g','1 L = 1 000 mL','Choisir l’unité adaptée à l’objet'],exercises:[
    Exercise(id:'core_math_ce2_mc1',lessonId:'core_math_ce2_mass_capacity',question:'Quelle unité convient à la masse d’un sac de riz ?',options:['Kilogramme','Litre','Centimètre'],correctIndex:0,difficulty:ExerciseDifficulty.easy,explanation:'Le kilogramme mesure la masse.'),
    Exercise(id:'core_math_ce2_mc2',lessonId:'core_math_ce2_mass_capacity',question:'1 litre correspond à…',options:['100 mL','1 000 mL','10 000 mL'],correctIndex:1,difficulty:ExerciseDifficulty.easy,explanation:'1 L = 1 000 mL.'),
    Exercise(id:'core_math_ce2_mc3',lessonId:'core_math_ce2_mass_capacity',question:'2 kg correspondent à combien de grammes ?',options:['200 g','2 000 g','20 000 g'],correctIndex:1,difficulty:ExerciseDifficulty.medium,explanation:'2 × 1 000 = 2 000 g.'),
  ]),
  AnnualMathUnit(level:SchoolLevel.cm1,code:'cm1',unitOrder:3,title:'Division et partage avec reste',lessonId:'core_math_cm1_division',lessonTitle:'Effectuer une division avec reste',summary:'Comprendre le quotient et le reste dans un partage.',content:'Lorsqu’on partage une quantité en groupes égaux, le quotient indique le nombre d’objets dans chaque groupe. Parfois, il reste des objets. Exemple : 17 ÷ 5 = 3 reste 2, car 5 × 3 = 15 et 17 − 15 = 2. Le reste doit être inférieur au diviseur.',keyPoints:['Dividende = diviseur × quotient + reste','Le reste est inférieur au diviseur','Vérifier la division par multiplication'],exercises:[
    Exercise(id:'core_math_cm1_dv1',lessonId:'core_math_cm1_division',question:'17 ÷ 5 = ?',options:['3 reste 2','2 reste 3','4 reste 1'],correctIndex:0,difficulty:ExerciseDifficulty.medium,explanation:'5 × 3 = 15 et 17 − 15 = 2.'),
    Exercise(id:'core_math_cm1_dv2',lessonId:'core_math_cm1_division',question:'Quel est le reste de 23 ÷ 4 ?',options:['1','2','3'],correctIndex:2,difficulty:ExerciseDifficulty.medium,explanation:'4 × 5 = 20 ; il reste 3.'),
    Exercise(id:'core_math_cm1_dv3',lessonId:'core_math_cm1_division',question:'Dans 29 ÷ 6 = 4 reste 5, quel nombre est le diviseur ?',options:['29','6','4'],correctIndex:1,difficulty:ExerciseDifficulty.easy,explanation:'Le diviseur est le nombre par lequel on partage : 6.'),
  ]),
  AnnualMathUnit(level:SchoolLevel.cm2,code:'cm2',unitOrder:3,title:'Pourcentages simples et conversions',lessonId:'core_math_cm2_percent_units',lessonTitle:'Calculer un pourcentage simple et convertir',summary:'Comprendre 10 %, 25 %, 50 % et quelques conversions usuelles.',content:'Un pourcentage exprime une part sur 100. 50 % signifie la moitié, 25 % le quart et 10 % un dixième. Pour trouver 50 % de 80, calcule 80 ÷ 2 = 40. Pour convertir une longueur, rappelle-toi que 1 km = 1 000 m et 1 m = 100 cm.',keyPoints:['50 % = la moitié','25 % = le quart','10 % = un dixième','1 km = 1 000 m'],exercises:[
    Exercise(id:'core_math_cm2_pc1',lessonId:'core_math_cm2_percent_units',question:'50 % de 60 vaut…',options:['15','30','50'],correctIndex:1,difficulty:ExerciseDifficulty.medium,explanation:'50 % représente la moitié : 60 ÷ 2 = 30.'),
    Exercise(id:'core_math_cm2_pc2',lessonId:'core_math_cm2_percent_units',question:'25 % de 40 vaut…',options:['10','20','25'],correctIndex:0,difficulty:ExerciseDifficulty.medium,explanation:'25 % représente le quart : 40 ÷ 4 = 10.'),
    Exercise(id:'core_math_cm2_pc3',lessonId:'core_math_cm2_percent_units',question:'3 km correspondent à…',options:['300 m','3 000 m','30 000 m'],correctIndex:1,difficulty:ExerciseDifficulty.easy,explanation:'3 × 1 000 = 3 000 m.'),
  ]),
]; 

final annualMathSubjects = SchoolLevel.values.take(6).map((level) {
  final code = switch (level) {
    SchoolLevel.cp1 => 'cp1',
    SchoolLevel.cp2 => 'cp2',
    SchoolLevel.ce1 => 'ce1',
    SchoolLevel.ce2 => 'ce2',
    SchoolLevel.cm1 => 'cm1',
    SchoolLevel.cm2 => 'cm2',
    _ => 'primary',
  };
  return Subject(id:'${level.name}_math',name:'Mathématiques — cours de l’année',iconName:'calculator',colorHex:'006A4E',level:level,totalChapters:3);
}).toList();

final annualMathChapters = annualMathUnits.map((unit) => Chapter(
  id:unit.chapterId,subjectId:unit.subjectId,title:'Unité ${unit.unitOrder} — ${unit.title}',
  order:unit.unitOrder,term: termForAnnualUnit(unit.unitOrder, annualMathUnits.where((item) => item.code == unit.code).length),totalLessons:1,
)).toList();

final annualMathLessons = annualMathUnits.map((unit) => Lesson(
  id:unit.lessonId,chapterId:unit.chapterId,title:unit.lessonTitle,
  summary:unit.summary,content:unit.content,keyPoints:unit.keyPoints,durationMinutes:18,
)).toList();

final annualMathExercises = annualMathUnits.expand((unit)=>unit.exercises).toList();
