import '../models/models.dart';

class AnnualPremiereMathUnit {
  final int order;
  final String title, lessonId, lessonTitle, summary, content;
  final List<String> keyPoints;
  final List<Exercise> exercises;
  const AnnualPremiereMathUnit({
    required this.order, required this.title, required this.lessonId,
    required this.lessonTitle, required this.summary, required this.content,
    required this.keyPoints, required this.exercises,
  });
  String get subjectId => 'core_math_premiere_scientifique';
  String get chapterId => 'core_math_premiere_scientifique_unit_$order';
}

const annualPremiereMathUnits = <AnnualPremiereMathUnit>[
  AnnualPremiereMathUnit(order:1,title:'Suites numériques',lessonId:'core_math_1ere_sequences',lessonTitle:'Étudier une suite arithmétique ou géométrique',summary:'Définir une suite, calculer ses termes et reconnaître ses modes de génération.',content:'Une suite numérique associe à chaque entier naturel n un nombre u_n. Elle peut être définie explicitement par u_n=f(n), ou par récurrence à partir d’un terme initial et d’une relation. Une suite arithmétique vérifie u_(n+1)=u_n+r ; sa raison est r et u_n=u_0+nr. Une suite géométrique vérifie u_(n+1)=q u_n ; sa raison est q et u_n=u_0 q^n. Pour identifier le type, compare les différences successives ou les quotients successifs lorsque ceux-ci existent. Dans un problème, précise toujours l’indice de départ.',keyPoints:['Arithmétique : différence constante r','Géométrique : quotient constant q','Formule explicite et relation de récurrence'],exercises:[
Exercise(id:'core_1ere_seq_1',lessonId:'core_math_1ere_sequences',question:'Une suite vérifie u_(n+1)=u_n+4. Elle est…',options:['Arithmétique de raison 4','Géométrique de raison 4','Constante'],correctIndex:0,explanation:'La différence entre deux termes consécutifs est constante et vaut 4.'),
Exercise(id:'core_1ere_seq_2',lessonId:'core_math_1ere_sequences',question:'Si u_0=3 et q=2 pour une suite géométrique, u_3 vaut…',options:['24','12','18'],correctIndex:0,explanation:'u_3=u_0×q³=3×8=24.'),
Exercise(id:'core_1ere_seq_3',lessonId:'core_math_1ere_sequences',question:'Pour reconnaître une suite arithmétique, on étudie…',options:['La différence u_(n+1)−u_n','Le produit des termes','La somme des indices'],correctIndex:0,explanation:'Une suite arithmétique possède une différence constante entre termes consécutifs.'),
]),
AnnualPremiereMathUnit(order:2,title:'Dérivation et tangente',lessonId:'core_math_1ere_derivation',lessonTitle:'Calculer une dérivée et déterminer une tangente',summary:'Comprendre le nombre dérivé, utiliser les règles de dérivation et écrire une tangente.',content:'Le nombre dérivé f\'(a) est le coefficient directeur de la tangente à la courbe de f au point d’abscisse a. La tangente a pour équation y=f\'(a)(x−a)+f(a). Règles usuelles : la dérivée d’une constante est 0, celle de x est 1, celle de x² est 2x ; la dérivée d’une somme est la somme des dérivées. Pour f(x)=ax+b, f\'(x)=a. Vérifie le point de contact en remplaçant x par a dans l’équation de la tangente.',keyPoints:['f\'(a) : pente de la tangente','Tangente : y=f\'(a)(x−a)+f(a)','(x²)\'=2x'],exercises:[
Exercise(id:'core_1ere_der_1',lessonId:'core_math_1ere_derivation',question:'La dérivée de f(x)=x² est…',options:['2x','x','2'],correctIndex:0,explanation:'La règle de dérivation de x² donne 2x.'),
Exercise(id:'core_1ere_der_2',lessonId:'core_math_1ere_derivation',question:'Si f\'(2)=3, le coefficient directeur de la tangente en x=2 est…',options:['3','2','5'],correctIndex:0,explanation:'Le nombre dérivé en 2 est précisément la pente de cette tangente.'),
Exercise(id:'core_1ere_der_3',lessonId:'core_math_1ere_derivation',question:'La dérivée d’une fonction constante est…',options:['0','1','La constante'],correctIndex:0,explanation:'Une fonction constante ne varie pas : son taux de variation est nul.'),
]),
AnnualPremiereMathUnit(order:3,title:'Étude des fonctions et variations',lessonId:'core_math_1ere_variations',lessonTitle:'Étudier le sens de variation à l’aide de la dérivée',summary:'Relier le signe de la dérivée aux variations et rechercher les extremums.',content:'Sur un intervalle, si f\'(x) est positive, f est croissante ; si f\'(x) est négative, f est décroissante. Les points où f\'(x)=0 sont des points critiques à examiner. Un changement de signe de la dérivée de + vers − indique un maximum local ; de − vers + indique un minimum local. Pour étudier une fonction, déterminer son domaine, calculer sa dérivée, résoudre f\'(x)=0, dresser le tableau de signes puis le tableau de variations. Ne conclus pas à un extremum sans étudier le changement de signe.',keyPoints:['f\'(x)>0 : fonction croissante','f\'(x)<0 : fonction décroissante','Étudier le signe avant de conclure sur un extremum'],exercises:[
Exercise(id:'core_1ere_var_1',lessonId:'core_math_1ere_variations',question:'Si f\'(x)<0 sur un intervalle, f y est…',options:['Décroissante','Croissante','Constante nécessairement'],correctIndex:0,explanation:'Une dérivée négative indique que les valeurs de la fonction diminuent.'),
Exercise(id:'core_1ere_var_2',lessonId:'core_math_1ere_variations',question:'Un changement de signe de f\\' de + vers − correspond à…',options:['Un maximum local','Un minimum local','Aucun extremum possible'],correctIndex:0,explanation:'La fonction croît puis décroît : elle atteint un maximum local.'),
Exercise(id:'core_1ere_var_3',lessonId:'core_math_1ere_variations',question:'Avant de dresser un tableau de variations, on étudie notamment…',options:['Le signe de la dérivée','La couleur de la courbe','Le périmètre du repère'],correctIndex:0,explanation:'Le signe de la dérivée permet de déterminer les intervalles de croissance et décroissance.'),
]),
AnnualPremiereMathUnit(order:4,title:'Trigonométrie et cercle',lessonId:'core_math_1ere_trigonometrie',lessonTitle:'Mesurer les angles et utiliser le cercle trigonométrique',summary:'Passer des degrés aux radians et lire sinus et cosinus sur le cercle unité.',content:'Un angle de 180° correspond à π radians et un tour complet à 2π radians. Pour convertir des degrés en radians, multiplier par π/180 ; pour convertir des radians en degrés, multiplier par 180/π. Sur le cercle trigonométrique de rayon 1, le point associé à l’angle t a pour coordonnées (cos t ; sin t). On retrouve ainsi les signes du sinus et du cosinus selon le quadrant. Les angles associés permettent de ramener un calcul à des angles de référence.',keyPoints:['180° = π radians','Point du cercle : (cos t ; sin t)','Le signe dépend du quadrant'],exercises:[
Exercise(id:'core_1ere_trig_1',lessonId:'core_math_1ere_trigonometrie',question:'90° en radians vaut…',options:['π/2','π','2π'],correctIndex:0,explanation:'90×π/180=π/2.'),
Exercise(id:'core_1ere_trig_2',lessonId:'core_math_1ere_trigonometrie',question:'Sur le cercle trigonométrique, l’abscisse du point associé à t est…',options:['cos t','sin t','tan t'],correctIndex:0,explanation:'Les coordonnées du point sont (cos t ; sin t).'),
Exercise(id:'core_1ere_trig_3',lessonId:'core_math_1ere_trigonometrie',question:'Un tour complet correspond à…',options:['2π radians','π/2 radians','π/4 radians'],correctIndex:0,explanation:'Un tour complet mesure 360°, soit 2π radians.'),
]),
AnnualPremiereMathUnit(order:5,title:'Probabilités conditionnelles',lessonId:'core_math_1ere_probabilites',lessonTitle:'Calculer une probabilité conditionnelle',summary:'Utiliser les événements, les arbres pondérés et la formule des probabilités totales.',content:'Pour deux événements A et B avec P(A)>0, la probabilité de B sachant A est P_A(B)=P(A∩B)/P(A). On en déduit P(A∩B)=P(A)×P_A(B). Dans un arbre pondéré, la somme des probabilités des branches issues d’un même nœud vaut 1 ; la probabilité d’un chemin est le produit des probabilités de ses branches. La formule des probabilités totales permet d’additionner les chemins qui conduisent à un même événement. Identifie clairement la population de référence lorsque tu interprètes une probabilité conditionnelle.',keyPoints:['P_A(B)=P(A∩B)/P(A)','Produit le long d’un chemin','Addition des chemins disjoints'],exercises:[
Exercise(id:'core_1ere_prob_1',lessonId:'core_math_1ere_probabilites',question:'Si P(A∩B)=0,12 et P(A)=0,4, P_A(B) vaut…',options:['0,3','0,48','0,52'],correctIndex:0,explanation:'P_A(B)=0,12/0,4=0,3.'),
Exercise(id:'core_1ere_prob_2',lessonId:'core_math_1ere_probabilites',question:'Dans un arbre pondéré, la probabilité d’un chemin se calcule par…',options:['Le produit des branches','La somme de toutes les branches','La différence des branches'],correctIndex:0,explanation:'On multiplie les probabilités successives le long du chemin.'),
Exercise(id:'core_1ere_prob_3',lessonId:'core_math_1ere_probabilites',question:'Les probabilités des branches issues d’un même nœud ont pour somme…',options:['1','0','2'],correctIndex:0,explanation:'Les branches représentent tous les cas possibles à partir du nœud.'),
]),
AnnualPremiereMathUnit(order:6,title:'Produit scalaire et géométrie',lessonId:'core_math_1ere_produit_scalaire',lessonTitle:'Utiliser le produit scalaire dans le plan',summary:'Calculer un produit scalaire et caractériser l’orthogonalité.',content:'Pour deux vecteurs u et v, le produit scalaire est un nombre réel. Dans un repère orthonormé, si u=(x;y) et v=(x\';y\'), alors u·v=xx\'+yy\'. Géométriquement, u·v=||u|| ||v|| cos θ. Deux vecteurs non nuls sont orthogonaux si et seulement si leur produit scalaire est nul. Pour deux points A, B et C, on peut utiliser les coordonnées des vecteurs pour étudier un angle ou démontrer une perpendicularité. Attention à ne pas confondre produit scalaire et produit des normes.',keyPoints:['u·v=xx\'+yy\' en repère orthonormé','u·v=||u|| ||v|| cos θ','Orthogonalité : u·v=0'],exercises:[
Exercise(id:'core_1ere_ps_1',lessonId:'core_math_1ere_produit_scalaire',question:'Pour u=(2;3) et v=(4;1), u·v vaut…',options:['11','9','14'],correctIndex:0,explanation:'2×4+3×1=8+3=11.'),
Exercise(id:'core_1ere_ps_2',lessonId:'core_math_1ere_produit_scalaire',question:'Deux vecteurs non nuls sont orthogonaux lorsque leur produit scalaire est…',options:['Nul','Égal à 1','Toujours positif'],correctIndex:0,explanation:'Le cosinus de l’angle droit vaut zéro, donc le produit scalaire est nul.'),
Exercise(id:'core_1ere_ps_3',lessonId:'core_math_1ere_produit_scalaire',question:'Dans un repère orthonormé, (1;2)·(3;4) vaut…',options:['11','10','14'],correctIndex:0,explanation:'1×3+2×4=3+8=11.'),
]),
];

final annualPremiereMathSubject = Subject(
  id:'core_math_premiere_scientifique',
  name:'Mathématiques — Première scientifique : programme annuel',
  iconName:'calculate',colorHex:'1565C0',level:SchoolLevel.premiere,
  track:SchoolTrack.scientific,totalChapters:annualPremiereMathUnits.length,
);
final annualPremiereMathChapters = annualPremiereMathUnits.map((unit)=>Chapter(
  id:unit.chapterId,subjectId:unit.subjectId,title:'Chapitre ${unit.order} — ${unit.title}',
  order:unit.order,term:termForAnnualUnit(unit.order,annualPremiereMathUnits.length),totalLessons:1,
)).toList();
final annualPremiereMathLessons = annualPremiereMathUnits.map((unit)=>Lesson(
  id:unit.lessonId,chapterId:unit.chapterId,title:unit.lessonTitle,
  summary:unit.summary,content:unit.content,keyPoints:unit.keyPoints,durationMinutes:35,
)).toList();
final annualPremiereMathExercises = annualPremiereMathUnits.expand((unit)=>unit.exercises).toList();
